#!/usr/bin/env bash
set -Eeuo pipefail

# ——— Paths ———
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WATCHLIST="$ROOT/watchlist.txt"
STATE_DIR="$ROOT/state"
BASELINE="$STATE_DIR/baseline.tsv"
LOG_DIR="$ROOT/logs"
mkdir -p "$STATE_DIR" "$LOG_DIR"

LOG="$LOG_DIR/report_$(date +%F_%H%M%S).log"
DAYS_TO_KEEP=14
TMP_CURR="$(mktemp)"
trap 'rm -f "$TMP_CURR"' EXIT

die() { echo "ERROR: $*" >&2; exit 1; }

# Collect files from watchlist (files + all readable files under directories)
build_file_set() {
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" =~ ^# ]] && continue
    if [[ -d "$line" ]]; then
      # All readable regular files under directory, smaller than 2MB
      find "$line" -type f -size -2M -readable 2>/dev/null
    elif [[ -f "$line" ]]; then
      [[ -r "$line" ]] && echo "$line" || echo "WARN: not readable: $line" >&2
    else
      echo "WARN: missing path: $line" >&2
    fi
  done < "$WATCHLIST" | sort -u
}

# Compute PATH<TAB>SHA256 for current files into target file
compute_tsv() {
  local out="$1"
  : > "$out"
  while IFS= read -r f; do
    if [[ -r "$f" ]]; then
      # Prefer sudo (for /etc/*), fall back to user if sudo not needed
      local sum
      sum="$(sudo sha256sum "$f" 2>/dev/null | awk '{print $1}')" || true
      [[ -z "${sum}" ]] && sum="$(sha256sum "$f" 2>/dev/null | awk '{print $1}')" || true
      if [[ -n "$sum" ]]; then
        printf "%s\t%s\n" "$f" "$sum" >> "$out"
      else
        echo "WARN: cannot hash $f" >&2
      fi
    else
      echo "WARN: cannot read $f" >&2
    fi
  done < <(build_file_set)
}

# Load PATH->HASH into an associative array
load_map() {
  local file="$1" varname="$2"
  declare -n map="$varname"
  map=()
  [[ -f "$file" ]] || return 0
  while IFS=$'\t' read -r p h; do
    [[ -n "$p" && -n "$h" ]] && map["$p"]="$h"
  done < "$file"
}

init_baseline() {
  echo "Initializing baseline from watchlist..."
  compute_tsv "$BASELINE"
  echo "Baseline saved: $BASELINE ($(wc -l < "$BASELINE") files)"
}

update_baseline() {
  echo "Updating baseline to current state..."
  compute_tsv "$TMP_CURR"
  mv "$TMP_CURR" "$BASELINE"
  echo "Baseline updated: $BASELINE ($(wc -l < "$BASELINE") files)"
}

scan() {
  [[ -f "$BASELINE" ]] || die "Baseline missing. Run: sudo ./$(basename "$0") --init"
  compute_tsv "$TMP_CURR"

  declare -A BASE CURR
  load_map "$BASELINE" BASE
  load_map "$TMP_CURR" CURR

  local changed=0 added=0 removed=0

  {
    echo "🛡️ CONFIGSENTINEL REPORT — $(date)"
    echo "Baseline: $BASELINE"
    echo "Scan files: $(wc -l < "$TMP_CURR")"
    echo "--------------------------------------------------"

    echo ""
    echo "Modified files:"
    for p in "${!CURR[@]}"; do
      if [[ -n "${BASE[$p]+x}" && "${CURR[$p]}" != "${BASE[$p]}" ]]; then
        echo "  M  $p"
        ((changed++))
      fi
    done
    [[ $changed -eq 0 ]] && echo "  (none)"

    echo ""
    echo "New files (not in baseline):"
    for p in "${!CURR[@]}"; do
      if [[ -z "${BASE[$p]+x}" ]]; then
        echo "  A  $p"
        ((added++))
      fi
    done
    [[ $added -eq 0 ]] && echo "  (none)"

    echo ""
    echo "Missing files (were in baseline):"
    for p in "${!BASE[@]}"; do
      if [[ -z "${CURR[$p]+x}" ]]; then
        echo "  D  $p"
        ((removed++))
      fi
    done
    [[ $removed -eq 0 ]] && echo "  (none)"

    echo ""
    echo "Summary: modified=$changed added=$added removed=$removed"
    echo "Log saved: $LOG"
  } | tee "$LOG"

  # prune old logs
  find "$LOG_DIR" -type f -name "*.log" -mtime +$DAYS_TO_KEEP -delete 2>/dev/null || true

  (( changed + added + removed > 0 )) && exit 2 || exit 0
}

case "${1-}" in
  --init)   init_baseline ;;
  --update) update_baseline ;;
  ""|--scan) scan ;;
  *) echo "Usage: sudo ./$(basename "$0") [--init | --update]"; exit 1 ;;
esac


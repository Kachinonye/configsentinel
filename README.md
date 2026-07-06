# ⚙️ ConfigSentinel — Linux Configuration Integrity Monitoring Tool

**ConfigSentinel** is a Bash-based Linux configuration integrity monitoring utility that detects changes to critical system configuration files and alerts administrators to configuration drift.

Designed as a practical Linux administration and security project, ConfigSentinel helps maintain system consistency by comparing current configurations against a trusted baseline while generating detailed audit logs.

---

## ✨ Features

- ⚙️ Monitors critical Linux configuration files
- 🔍 Detects modified, missing, and newly created configuration files
- 📋 Baseline initialization and update workflow
- 📝 Timestamped audit logging
- 🧹 Automatic log pruning
- ⏰ Cron-friendly automation
- 🐧 Compatible with most Linux distributions

---

## 📂 Project Structure

```text
ConfigSentinel/
├── configsentinel.sh
├── watchlist.txt
├── logs/
├── state/
└── README.md
```

---

## 🚀 Installation

Clone the repository:

```bash
git clone https://github.com/Kachinonye/ConfigSentinel.git
```

Navigate to the project directory:

```bash
cd ConfigSentinel
```

Make the script executable:

```bash
chmod +x configsentinel.sh
```

---

## ▶️ Usage

### Initialize the baseline

```bash
sudo ./configsentinel.sh --init
```

### Run a configuration scan

```bash
sudo ./configsentinel.sh
```

---

## 📋 Monitored Configuration Files

ConfigSentinel can monitor any Linux configuration files, including:

- SSH configuration
- sudoers
- systemd unit files
- cron jobs
- APT repositories
- Network configuration
- Custom application configuration

The monitored paths are defined in:

```text
watchlist.txt
```

---

## 💼 Skills Demonstrated

This project showcases practical experience with:

- Linux System Administration
- Bash Shell Scripting
- Configuration Management
- Security Monitoring
- Integrity Verification
- Automation
- Audit Logging
- Cron Scheduling
- Technical Documentation

---

## 🎯 Use Cases

ConfigSentinel is ideal for:

- Linux System Administrators
- DevOps Engineers
- Cloud Engineers
- Security Teams
- Server Compliance Monitoring
- Home Lab Environments

---

## 🔮 Planned Enhancements

Future releases may include:

- Email notifications
- Slack and Discord alerts
- HTML reports
- JSON export
- File hashing (SHA-256)
- Configuration version history
- Multi-server monitoring
- Configurable alert rules

---

## 👨‍💻 Author

**Kachinonye Nmezi**

Linux Administrator | Bash Automation Specialist | AWS Cloud Learner

GitHub: https://github.com/Kachinonye

LinkedIn: https://www.linkedin.com/in/kachinonye-nmezi-74170723b/

---

## 📜 License

Licensed under the MIT License.

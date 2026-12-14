# SSH Brute Force Detection and Auto Blocking System
SSH brute force detection and IP blocking using Bash scripting and FirewallD


## 1. Introduction

SSH Brute Force Detection and Auto Blocking System is a Linux-based cybersecurity project developed using Bash scripting and FirewallD.

The purpose of this project is to monitor SSH authentication logs, identify repeated failed login attempts, detect suspicious IP addresses, and block them using firewall rules.

## 2. Objective

- Monitor SSH authentication logs.
- Detect repeated failed login attempts.
- Identify suspicious IP addresses.
- Automatically block suspicious IPs using FirewallD.
- Maintain a record of security actions.

## 3. Technologies Used

- Programming Language: Bash Scripting
- Operating System: Linux
- Firewall: FirewallD
- Log Monitoring: grep, awk, journalctl
- Text Processing: sort, uniq

## 4. Working Methodology

1. The script reads SSH authentication logs.
2. It searches for failed password attempts.
3. It extracts the source IP addresses.
4. It counts failed attempts from each IP.
5. It compares the count with the configured threshold.
6. It checks whether the IP is whitelisted or already blocked.
7. It blocks qualifying IP addresses through FirewallD when block mode is enabled.
8. It records the actions in a separate log file.

## 5. Key Features

- SSH failed login monitoring.
- IP address extraction.
- Failed login attempt counting.
- Configurable threshold.
- IP whitelist protection.
- Dry-run mode.
- FirewallD integration.
- Action logging.

## 6. Execution Modes

**Dry Run Mode:** Displays which IP addresses would be blocked without actually applying blocking rules.

**Block Mode:** Applies firewall rules to block qualifying IP addresses.

## 7. Advantages

- Automates basic SSH security monitoring.
- Helps identify repeated failed login attempts.
- Reduces manual log monitoring.
- Provides an action log for investigation.
- Demonstrates Linux security automation.

## 8. Limitations

- Currently supports IPv4 extraction only.
- Uses historical log entries rather than a defined time window.
- Requires root privileges.
- Requires FirewallD to be installed and running.
- Does not distinguish all legitimate login failures from malicious activity.

## 9. Conclusion

This project demonstrates how Bash scripting and Linux firewall management can be used to automate basic SSH security monitoring.

It provides practical knowledge of Linux authentication logs, IP address analysis, firewall management, and security automation.

# Screenshots Demonstrates SSH Brute-Force Detection, Authentication Log-Monitoring, and IP Blocking Functionality. 
<img width="1164" height="605" alt="Screenshot_2026-12-14_14_18_25" src="https://github.com/user-attachments/assets/a3163cc1-9ec4-4c24-9c09-bfe2c845786f" />
<img width="1164" height="605" alt="Screenshot_2026-12-14_14_18_59" src="https://github.com/user-attachments/assets/d5472e2e-655c-4da2-a75f-5f4c2cfb3db8" />

#!/bin/bash
# ssh_blocker.sh - SSH brute-force detector and auto-blocker (Bash + FirewallD)
#
# How it works:
#   1. Reads the SSH auth log
#   2. Counts failed login attempts per IP
#   3. If an IP crosses the threshold, blocks it using FirewallD
#   4. Writes every action to a log file
#
# Usage:
#   sudo ./ssh_blocker.sh            -> DRY RUN (only shows, does NOT block)
#   sudo ./ssh_blocker.sh --block    -> actually blocks the IPs

# ---------- Settings (change these) ----------
THRESHOLD=5                                  # failed attempts before blocking
WHITELIST=("127.0.0.1" "192.168.1.100")       # IPs that must NEVER be blocked (put your own IP!)
ACTION_LOG="/var/log/ssh_blocker.log"        # where this script writes its actions
# ---------------------------------------------

DRY_RUN=1
[[ "$1" == "--block" ]] && DRY_RUN=0

# Must be root (reading auth log and using firewall-cmd needs it)
if [[ $EUID -ne 0 ]]; then
    echo "Please run as root: sudo $0 $*"
    exit 1
fi

log_action() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1" | tee -a "$ACTION_LOG"
}

# Step 1: read failed SSH logins from the right source
get_failed_logs() {
    if [[ -f /var/log/secure ]]; then            # Red Hat / CentOS / Fedora
        grep "Failed password" /var/log/secure
    elif [[ -f /var/log/auth.log ]]; then        # Debian / Ubuntu / Kali (older)
        grep "Failed password" /var/log/auth.log
    else                                         # systemd journal fallback
        journalctl -u sshd -u ssh --no-pager 2>/dev/null | grep "Failed password"
    fi
}

is_whitelisted() {
    local ip="$1"
    for w in "${WHITELIST[@]}"; do
        [[ "$ip" == "$w" ]] && return 0
    done
    return 1
}

is_already_blocked() {
    firewall-cmd --list-rich-rules | grep -q "address=\"$1\""
}

block_ip() {
    local ip="$1"
    firewall-cmd --permanent --add-rich-rule="rule family=\"ipv4\" source address=\"$ip\" reject" >/dev/null
    firewall-cmd --reload >/dev/null
}

# Step 2: count failed attempts per IP
# "Failed password for [invalid user] NAME from 1.2.3.4 port 22 ssh2"
FAILED_IPS=$(get_failed_logs | grep -oE 'from [0-9]{1,3}(\.[0-9]{1,3}){3}' | awk '{print $2}' | sort | uniq -c | sort -rn)

if [[ -z "$FAILED_IPS" ]]; then
    echo "No failed SSH logins found."
    exit 0
fi

[[ $DRY_RUN -eq 1 ]] && echo "=== DRY RUN MODE (use --block to really block) ==="

# Step 3 and 4: check threshold, block, log
while read -r count ip; do
    if (( count >= THRESHOLD )); then
        if is_whitelisted "$ip"; then
            log_action "SKIPPED  $ip ($count failed attempts) - whitelisted"
        elif is_already_blocked "$ip"; then
            log_action "ALREADY  $ip ($count failed attempts) - already blocked"
        elif [[ $DRY_RUN -eq 1 ]]; then
            log_action "WOULD BLOCK $ip ($count failed attempts)"
        else
            block_ip "$ip"
            log_action "BLOCKED  $ip ($count failed attempts)"
        fi
    fi
done <<< "$FAILED_IPS"

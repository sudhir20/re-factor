#!/bin/bash

# ==============================================================================
# RHEL 9/10 System & Network Verification Script
# ==============================================================================

# Colors for better readability
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}=====================================================================${NC}"
echo -e "${CYAN}       RHEL 9/10 System Health & Network Verification Script         ${NC}"
echo -e "${CYAN}=====================================================================${NC}"
echo -e "Date: $(date)"
echo -e "Executed by: $(whoami)\n"

# 1. Hostname Information
echo -e "${YELLOW}[1] Hostname Information:${NC}"
if command -v hostnamectl &> /dev/null; then
    hostnamectl
else
    echo "Hostname: $(hostname)"
fi
echo ""

# 2. IP Address & Network Interfaces
echo -e "${YELLOW}[2] IP Address & Network Interfaces:${NC}"
echo "Active IPv4 Interfaces:"
# Using ip command for clean output (Interface Name + IP/Mask)
ip -4 -br addr show | awk '{printf "  %-15s %s\n", $1, $3}'
echo -e "\nPrimary IP(s): ${GREEN}$(hostname -I)${NC}"
echo ""

# 3. Firewall Status (firewalld)
echo -e "${YELLOW}[3] Firewall Status (firewalld):${NC}"
if systemctl is-active --quiet firewalld; then
    echo -e "  Service Status: ${GREEN}Active (Running)${NC}"
    echo "  Firewall State: $(firewall-cmd --state)"
    echo "  Default Zone  : $(firewall-cmd --get-default-zone)"
    echo "  Open Services : $(firewall-cmd --list-services | sed 's/ /, /g')"
    echo "  Open Ports    : $(firewall-cmd --list-ports | sed 's/ /, /g')"
else
    echo -e "  Service Status: ${RED}Inactive or Not Installed${NC}"
fi
echo ""

# 4. SELinux Status
echo -e "${YELLOW}[4] SELinux Status:${NC}"
if command -v getenforce &> /dev/null; then
    SELINUX_STATUS=$(getenforce)
    if [ "$SELINUX_STATUS" == "Enforcing" ]; then
        echo -e "  Status: ${GREEN}$SELINUX_STATUS${NC}"
    else
        echo -e "  Status: ${YELLOW}$SELINUX_STATUS${NC}"
    fi
else
    echo "  SELinux is not installed."
fi
echo ""

# 5. OS Version & Kernel
echo -e "${YELLOW}[5] OS Version & Kernel:${NC}"
echo "  OS Release: $(cat /etc/redhat-release)"
echo "  Kernel    : $(uname -r)"
echo ""

# 6. System Uptime & Load
echo -e "${YELLOW}[6] System Uptime & Load Average:${NC}"
echo "  $(uptime)"
echo ""

# 7. Memory Usage
echo -e "${YELLOW}[7] Memory Usage:${NC}"
free -h | grep -v "^Swap" | awk 'NR==1 || NR==2 {print "  " $0}'
echo ""

# 8. Disk Usage (Excluding temporary filesystems)
echo -e "${YELLOW}[8] Disk Usage (Root & Data partitions):${NC}"
df -hT -x tmpfs -x devtmpfs -x squashfs | awk 'NR==1 || $7 ~ /^\// {print "  " $0}'
echo ""

# 9. Pending System Updates (Quick Check)
echo -e "${YELLOW}[9] Pending DNF Updates:${NC}"
# Using a timeout so it doesn't hang if repos are slow
UPDATES=$(timeout 10s dnf check-update --quiet 2>/dev/null)
if [ $? -eq 0 ]; then
    echo -e "  ${GREEN}System is up to date.${NC}"
elif [ $? -eq 100 ]; then
    echo -e "  ${RED}There are pending updates available. Run 'dnf update' to apply.${NC}"
else
    echo -e "  ${YELLOW}Could not check for updates (Repository timeout or network issue).${NC}"
fi
echo ""

echo -e "${CYAN}=====================================================================${NC}"
echo -e "${CYAN}                      Verification Complete                          ${NC}"
echo -e "${CYAN}=====================================================================${NC}"
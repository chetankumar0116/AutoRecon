#!/bin/bash

# Colors
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
CYAN="\e[36m"
RESET="\e[0m"

clear

echo -e "${CYAN}"
echo " █████╗ ██╗   ██╗████████╗ ██████╗ "
echo "██╔══██╗██║   ██║╚══██╔══╝██╔═══██╗"
echo "███████║██║   ██║   ██║   ██║   ██║"
echo "██╔══██║██║   ██║   ██║   ██║   ██║"
echo "██║  ██║╚██████╔╝   ██║   ╚██████╔╝"
echo "╚═╝  ╚═╝ ╚═════╝    ╚═╝    ╚═════╝ "
echo " Automated Recon Framework"
echo -e "${RESET}"

if [ -z "$1" ]; then
    echo -e "${RED}Usage: ./autorecon.sh <target>${RESET}"
    exit
fi
TARGET=$1
if [[ ! "$TARGET" =~ ^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
    echo "[!] Invalid domain name: $TARGET"
    exit 1
fi
REPORT="report_$TARGET.txt"

echo "===================================" > "$REPORT"
echo " AUTO RECON - SCAN REPORT" >> "$REPORT"
echo " Scan Date: $(date)" >> "$REPORT"
echo " Target: $TARGET" >> "$REPORT"

echo -e "\n${BLUE}[+] WHOIS Lookup${RESET}"
WHOIS_OUTPUT=$(whois "$TARGET" 2>&1)
WHOIS_STATUS=$?
echo "$WHOIS_OUTPUT" | tee -a "$REPORT"
if [ "$WHOIS_STATUS" -eq 0 ]; then
    WHOIS_RESULT="Success"
else
    WHOIS_RESULT="Failed"
    echo "[!] WHOIS failed (exit code: $WHOIS_STATUS)" | tee -a "$REPORT"
fi

echo -e "\n${BLUE}[+] DNS Records${RESET}"
DNS_OUTPUT=$(dig @8.8.8.8 "$TARGET" A +time=5 +tries=1 +noall +answer 2>&1)
DNS_STATUS=$?
echo "$DNS_OUTPUT" | tee -a "$REPORT"
if [ "$DNS_STATUS" -eq 0 ] && [ -n "$DNS_OUTPUT" ]; then
    DNS_RESULT="Success"
else
    DNS_RESULT="Failed"
    echo "[!] DNS lookup failed (exit code: $DNS_STATUS)" | tee -a "$REPORT"
fi

echo -e "\n${BLUE}[+] NSLOOKUP${RESET}"
NSLOOKUP_OUTPUT=$(nslookup "$TARGET" 2>&1)
NSLOOKUP_STATUS=$?
echo "$NSLOOKUP_OUTPUT" | tee -a "$REPORT"
if [ "$NSLOOKUP_STATUS" -eq 0 ] && echo "$NSLOOKUP_OUTPUT" | grep -q "Address"; then
    NSLOOKUP_RESULT="Success"
else
    NSLOOKUP_RESULT="Failed"
    echo "[!] NSLOOKUP failed (exit code: $NSLOOKUP_STATUS)" | tee -a "$REPORT"
fi

echo -e "\n${BLUE}[+] HTTP Headers${RESET}"
CURL_OUTPUT=$(curl -I --max-time 10 "https://$TARGET" 2>&1)
CURL_STATUS=$?

echo "$CURL_OUTPUT" | tee -a "$REPORT"

if [ "$CURL_STATUS" -ne 0 ]; then
    echo "[!] CURL failed (exit code: $CURL_STATUS)" | tee -a "$REPORT"
fi
echo -e "\n${BLUE}[+] Nmap Top Ports Scan${RESET}"
NMAP_OUTPUT=$(nmap -Pn -F "$TARGET" 2>&1)
NMAP_STATUS=$?
echo "$NMAP_OUTPUT" | tee -a "$REPORT"
if [ "$NMAP_STATUS" -eq 0 ]; then
    NMAP_RESULT="Success"
else
    NMAP_RESULT="Failed"
    echo "[!] Nmap failed (exit code: $NMAP_STATUS)" | tee -a "$REPORT"
fi

echo -e "\n${GREEN}[✓] Recon Completed${RESET}"
echo -e "${GREEN}[✓] Report saved to $REPORT${RESET}"

echo "" >> "$REPORT"
echo "          SCAN SUMMARY" | tee -a "$REPORT"
echo "===================================" | tee -a "$REPORT"
echo "Target: $TARGET" | tee -a "$REPORT"
echo "WHOIS: $WHOIS_RESULT" | tee -a "$REPORT"
echo "DNS Lookup: $DNS_RESULT" | tee -a "$REPORT"
echo "NSLOOKUP: $NSLOOKUP_RESULT" | tee -a "$REPORT"

if [ "$CURL_STATUS" -eq 0 ]; then
    echo "HTTP Headers: Success" | tee -a "$REPORT"
else
    echo "HTTP Headers: Failed" | tee -a "$REPORT"
fi

echo "Nmap: $NMAP_RESULT" | tee -a "$REPORT"
echo "Scan Status: Finished" | tee -a "$REPORT"
echo "===================================" | tee -a "$REPORT"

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
WHOIS_OUTPUT=$(timeout 10s whois -h whois.markmonitor.com "$TARGET" 2>&1)
WHOIS_STATUS=$?
WHOIS_OUTPUT=$(printf '%s\n' "$WHOIS_OUTPUT" | sed '/^Interrupted by signal 15\.\.\.$/d')
echo "$WHOIS_OUTPUT" | tee -a "$REPORT"
if [ "$WHOIS_STATUS" -eq 0 ] || echo "$WHOIS_OUTPUT" | grep -qiE "Domain Name:|Registrar:|Name Server:"; then 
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

CURL_PROTOCOL="HTTPS"

CURL_OUTPUT=$(curl -sS -I \
    --connect-timeout 5 \
    --max-time 10 \
    -w $'\nHTTP_STATUS:%{http_code}\n' \
    "https://$TARGET" 2>&1)

CURL_STATUS=$?

if [ "$CURL_STATUS" -ne 0 ]; then
    echo "[!] HTTPS failed. Trying HTTP fallback..." | tee -a "$REPORT"

    CURL_PROTOCOL="HTTP"

    CURL_OUTPUT=$(curl -sS -I \
        --connect-timeout 5 \
        --max-time 10 \
        -w $'\nHTTP_STATUS:%{http_code}\n' \
        "http://$TARGET" 2>&1)

    CURL_STATUS=$?
fi

echo "$CURL_OUTPUT" | tee -a "$REPORT"

if [ "$CURL_STATUS" -eq 0 ]; then
    CURL_RESULT="Success"
    echo "[+] $CURL_PROTOCOL headers fetched successfully." | tee -a "$REPORT"
elif [ "$CURL_STATUS" -eq 28 ]; then
    CURL_RESULT="Timeout"
    echo "[!] $CURL_PROTOCOL connection timed out." | tee -a "$REPORT"
elif [ "$CURL_STATUS" -eq 7 ]; then
    CURL_RESULT="Connection Failed"
    echo "[!] Could not connect using $CURL_PROTOCOL." | tee -a "$REPORT"
elif [ "$CURL_STATUS" -eq 6 ]; then
    CURL_RESULT="DNS Failed"
    echo "[!] CURL could not resolve hostname." | tee -a "$REPORT"
else
    CURL_RESULT="Failed"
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

echo "HTTP Headers: $CURL_RESULT" | tee -a "$REPORT"

echo "Nmap: $NMAP_RESULT" | tee -a "$REPORT"
if [ "$WHOIS_RESULT" = "Success" ] && \
   [ "$DNS_RESULT" = "Success" ] && \
   [ "$NSLOOKUP_RESULT" = "Success" ] && \
   [ "$CURL_STATUS" -eq 0 ] && \
   [ "$NMAP_RESULT" = "Success" ]; then
    echo "Scan Status: Completed Successfully" | tee -a "$REPORT"
else
    echo "Scan Status: Completed with Errors" | tee -a "$REPORT"
fi
echo "===================================" | tee -a "$REPORT"


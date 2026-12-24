# 🔍 AutoRecon

**Automated Domain Reconnaissance Framework**

AutoRecon is a Bash-based reconnaissance tool designed to automate the initial information-gathering process during security assessments. It performs WHOIS lookups, DNS analysis, HTTP header checks, and Nmap top-port scanning, generating structured reports for easy review.

---

## ✨ Features

- 🌐 **WHOIS Lookup** – Retrieves domain registration information.
- 🔎 **DNS Lookup** – Collects domain DNS records.
- 📡 **NSLOOKUP** – Performs DNS resolution checks.
- 🌍 **HTTP Headers** – Retrieves website HTTP response headers using HTTPS with HTTP fallback.
- 🛡️ **Nmap Scan** – Scans the top 100 ports.
- 📄 **Report Generation** – Saves reconnaissance results in a text report.
- 📊 **Scan Summary** – Displays individual module results and overall scan status.

## ⚙️ Requirements

Make sure the following tools are installed:

- Git Bash
- Bash
- WHOIS
- Nmap
- Dig
- NSLookup
- cURL

## 🚀 Installation

Clone the repository:

```bash
git clone https://github.com/chetankumar0116/AutoRecon.git
```

Navigate into the project directory:

```bash
cd AutoRecon
```

Make the script executable (optional):

```bash
chmod +x autorecon.sh
```

## 💻 Usage

Run AutoRecon by providing a target domain:

```bash
bash autorecon.sh example.com
```

Replace `example.com` with your authorized target domain.


## Windows PowerShell Shortcut

You can create a short command to run AutoRecon directly from PowerShell.

1. Open your PowerShell profile:

```powershell
notepad $PROFILE
```

2. Add the following function (update the script path according to your installation):

```powershell
function autorecon {
    & "C:\Program Files\Git\bin\bash.exe" "C:\path\to\autorecon\autorecon.sh" $args
}
```

3. Save the profile and reload it:

```powershell
. $PROFILE
```

4. Run AutoRecon using the short command:

```powershell
autorecon example.com
```

## 📂 Project Structure

```text
AutoRecon/
│
├── autorecon.sh
├── package.sh
├── backups/
│   └── autorecon_v1.1_backup.sh
├── README.md
└── .gitignore
```

## 📄 Report Generation

After execution, AutoRecon automatically generates a text report containing the reconnaissance results.

Example:

```text
report_example.com.txt
```

## ⚠️ Disclaimer

AutoRecon is intended strictly for educational purposes and authorized security testing. Only scan domains and systems that you own or have explicit permission to assess.

The developer is not responsible for any misuse or damage caused by this tool.

## 👨‍💻 Author

**Chetan Kumar**

GitHub: [@chetankumar0116](https://github.com/chetankumar0116)

---

⭐ If you find AutoRecon useful, consider giving the repository a star!
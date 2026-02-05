# HTTP Enumeration Automation Script

A simple Bash script to automate basic web service reconnaissance during penetration testing or lab practice.

This script runs multiple tools against a target IP and port to collect useful information such as:
- HTTP headers
- Web technologies used
- Hidden directories and files
- Common vulnerabilities

It is designed for learning and for speeding up initial enumeration.

---

# Tools Used

This script automates the following tools:

- **curl** – Fetches HTTP headers and responses  
- **whatweb** – Detects technologies used by the website  
- **nikto** – Scans for known web server vulnerabilities  
- **gobuster** – Brute-forces directories and files  
- **robots.txt check** – Looks for hidden paths  
- **Common file checks** – Tests for common sensitive files  

---

# Requirements

Make sure these tools are installed:
curl
whatweb
nikto
gobuster

use this command , bash""
sudo apt install curl whatweb nikto gobuster

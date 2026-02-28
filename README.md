\# 🔐 SecureBackup



\*\*Encrypted PostgreSQL Backup System\*\*



\[!\[Shell Script](https://img.shields.io/badge/Shell-Bash-green.svg)](https://www.gnu.org/software/bash/)

\[!\[Database](https://img.shields.io/badge/Database-PostgreSQL-blue.svg)](https://www.postgresql.org/)

\[!\[Encryption](https://img.shields.io/badge/Encryption-GPG-red.svg)](https://gnupg.org/)



\## 📌 Overview



SecureBackup is an automated database backup solution with military-grade encryption. Built to demonstrate my transition from embedded systems security (automotive OTA encryption) to IT infrastructure security.



\## 🎯 Key Features



✅ \*\*Automated Backup\*\* - PostgreSQL full database dumps  

✅ \*\*Compression\*\* - gzip compression (~50% size reduction)  

✅ \*\*GPG Encryption\*\* - AES-256 encryption for data protection  

✅ \*\*Cron Scheduling\*\* - Automatic daily backups  

✅ \*\*Log Management\*\* - Detailed backup logs with timestamps  

✅ \*\*Retention Policy\*\* - Automatic cleanup of old backups (7 days)  



\## 🏗️ Architecture

```

┌─────────────────────────────────────┐

│  PostgreSQL Database                │

│  - ecommerce (sample DB)            │

│  - products, orders tables          │

└──────────────┬──────────────────────┘

&nbsp;              │

&nbsp;              ▼

┌─────────────────────────────────────┐

│  backup\_full.sh                     │

│  1. pg\_dump → SQL file (8.0K)       │

│  2. gzip → Compressed (4.0K)        │

│  3. GPG → Encrypted (4.0K)          │

└──────────────┬──────────────────────┘

&nbsp;              │

&nbsp;              ▼

┌─────────────────────────────────────┐

│  Encrypted Backup Storage           │

│  /var/backups/postgresql/           │

│  - ecommerce\_YYYYMMDD\_HHMMSS.gpg    │

│  - backup.log                       │

└─────────────────────────────────────┘

```



\## 🚀 Quick Start



\### Prerequisites



\- Ubuntu Server 24.04+

\- PostgreSQL 16+

\- GPG (GNU Privacy Guard)



\### Installation



\*\*1. Clone repository\*\*

```bash

git clone https://github.com/naimkim/SecureBackup.git

cd SecureBackup

```



\*\*2. Generate GPG key\*\*

```bash

gpg --gen-key

\# Real name: SecureBackup

\# Email: backup@serverguard.local

\# Passphrase: (your secure password)

```



\*\*3. Configure backup script\*\*

```bash

\# Edit backup\_full.sh if needed

nano backup\_full.sh



\# Set GPG recipient

GPG\_RECIPIENT="backup@serverguard.local"

```



\*\*4. Setup permissions\*\*

```bash

chmod +x backup\_full.sh

sudo mkdir -p /var/backups/postgresql

sudo chown $USER:$USER /var/backups/postgresql

```



\*\*5. Run backup\*\*

```bash

./backup\_full.sh

```



\### Automated Backups (Cron)

```bash

\# Edit crontab

crontab -e



\# Add daily backup at 2 AM

0 2 \* \* \* /home/ubuntu/backup\_full.sh >> /var/backups/postgresql/cron.log 2>\&1

```



\## 📊 Backup Process

```bash

\[2026-02-28 06:56:08] === SecureBackup Full Backup Started ===

\[2026-02-28 06:56:08] Step 1/4: Creating database dump...

\[2026-02-28 06:56:09] ✓ Dump created successfully (8.0K)

\[2026-02-28 06:56:09] Step 2/4: Compressing backup...

\[2026-02-28 06:56:09] ✓ Compressed to 4.0K

\[2026-02-28 06:56:09] Step 3/4: Encrypting backup...

\[2026-02-28 06:56:09] ✓ Encrypted successfully

\[2026-02-28 06:56:09] Step 4/4: Cleaning up old backups...

\[2026-02-28 06:56:09] ✓ Total backups: 1

\[2026-02-28 06:56:09] === Backup Completed Successfully ===

\[2026-02-28 06:56:09] Final file: /var/backups/postgresql/ecommerce\_full\_20260228\_065608.sql.gz.gpg (4.0K)

```



\## 🔓 Restore Process



\*\*1. Decrypt backup\*\*

```bash

gpg --decrypt ecommerce\_full\_20260228\_065608.sql.gz.gpg > backup.sql.gz

```



\*\*2. Decompress\*\*

```bash

gunzip backup.sql.gz

```



\*\*3. Restore to PostgreSQL\*\*

```bash

sudo -u postgres createdb ecommerce\_restore

sudo -u postgres psql ecommerce\_restore < backup.sql

```



\*\*4. Verify data\*\*

```bash

sudo -u postgres psql ecommerce\_restore -c "SELECT COUNT(\*) FROM products;"

```



\## 🔐 Security Features



\### Encryption Details

\- \*\*Algorithm\*\*: AES-256 (via GPG)

\- \*\*Key Type\*\*: RSA 3072-bit (public key cryptography)

\- \*\*Authentication\*\*: Passphrase-protected private key

\- \*\*Integrity\*\*: GPG signature verification



\### Security Best Practices Applied

✅ No plaintext backup files stored (deleted after encryption)  

✅ Secure key management with GPG keyring  

✅ Backup files have restricted permissions (600)  

✅ Passphrase never stored in scripts  

✅ Automated cleanup prevents disk exhaustion  



\## 📁 Project Structure

```

SecureBackup/

├── backup\_full.sh          # Main backup script

├── README.md               # This file

├── .gitignore              # Git ignore rules

└── requirements.txt        # Python dependencies (optional)

```



\## 🎓 Learning Outcomes



This project demonstrates:



✅ \*\*Database Administration\*\* - PostgreSQL backup/restore strategies  

✅ \*\*Data Security\*\* - Encryption, key management, secure storage  

✅ \*\*Bash Scripting\*\* - Automation, error handling, logging  

✅ \*\*System Administration\*\* - Cron jobs, file permissions, disk management  

✅ \*\*Disaster Recovery\*\* - RTO < 5 minutes, RPO < 24 hours  



\## 🔄 Roadmap



\- \[ ] Incremental backups (WAL archiving)

\- \[ ] Cloud storage integration (AWS S3, Google Cloud Storage)

\- \[ ] Multi-database support

\- \[ ] Email notifications on failure

\- \[ ] Backup verification automation

\- \[ ] Ansible playbook for deployment



\## 🤝 From Embedded to Infrastructure



\*\*Embedded Systems Background:\*\*

\- Automotive OTA firmware encryption (AES-256-GCM)

\- Secure boot and firmware integrity verification

\- Key lifecycle management with HSE (Hardware Security Engine)



\*\*Applied to Infrastructure:\*\*

\- Database encryption (GPG/AES-256)

\- Data integrity verification (checksums)

\- Secure key storage (GPG keyring)



\*\*Key Insight:\*\* Security principles are universal - whether protecting firmware updates in vehicles or database backups in data centers.



\## 👤 Author



\*\*Naim Kim\*\*



\- Embedded Software Engineer → IT Infrastructure Engineer

\- 3+ years automotive OTA \& security experience

\- GitHub: \[@naimkim](https://github.com/naimkim)

\- LinkedIn: \[naimkim2000](https://linkedin.com/in/naimkim2000)



\## 📝 License



MIT License - feel free to use for learning!



---



⭐ If this project helps you, please give it a star!


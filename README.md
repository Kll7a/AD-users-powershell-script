# Active Directory Lab Populator

A PowerShell script designed to automate the population of an Active Directory (AD) environment. It quickly generates Organizational Units (OUs), Security Groups, and a specified number of users with randomized group and OU assignments. Ideal for setting up test labs or simulating AD environments.

## ✨ Features

* **Automated OU Creation:** Creates structural OUs for different departments and a dedicated OU for security groups.
* **Security Group Generation:** Sets up global security groups corresponding to the departments.
* **Bulk User Provisioning:** Generates sequential user accounts (e.g., User01, User02) with standard passwords.
* **Randomized Assignment:** Automatically distributes new users randomly across the created OUs and Security Groups to simulate a realistic environment.
* **Idempotent Execution:** Checks if objects (OUs, Groups, Users) already exist before creating them to prevent duplication errors.

## 📋 Prerequisites

* Windows Server with Active Directory Domain Services (AD DS) installed.
* **ActiveDirectory** PowerShell module installed and loaded.
* Script must be run as a Domain Administrator or an account with equivalent AD write privileges.

## ⚙️ Configuration

Before running the script, open it in your preferred editor (like PowerShell ISE or VS Code) and update the **VARIABLES CONFIGURATION** section at the top to match your environment:

```powershell
# ==============================================================================
# VARIABLES CONFIGURATION
# ==============================================================================
$DomainBase    = "DC=lab,DC=local"       # Your domain distinguished name
$UPNSuffix     = "@lab.local"            # Your User Principal Name suffix
$Password      = "P@ssw0rd2026!"         # Default password for generated users

$UserCount     = 50                      # Total number of users to generate
$UserPrefix    = "User"                  # Prefix for user accounts
# ==============================================================================

```

You can also customize the `$OUNames` and `$GroupNames` arrays if you need specific department names.

## 🚀 Usage Instructions

1. **Download the Script:** Save the script as `Populate-ADLab.ps1` on your Domain Controller or a machine with RSAT tools installed.
2. **Open PowerShell:** Launch PowerShell with **Administrator** privileges.
3. **Set Execution Policy (if needed):** If script execution is restricted, temporarily bypass it by running:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force

```


4. **Execute the Script:** Run the script from the directory where it is saved:
```powershell
.\Populate-ADLab.ps1

```


5. **Verify:** Open Active Directory Users and Computers (ADUC) to verify the new hierarchy, groups, and populated users.

## ⚠️ Disclaimer

**For Lab Use Only.** This script hardcodes a default password for all users and sets them to never expire. Do not run this script in a production environment without modifying the security parameters to align with your organization's password policies.

```

```

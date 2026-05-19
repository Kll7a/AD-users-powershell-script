# ==============================================================================
# VARIABLES CONFIGURATION (Set parameters before execution)
# ==============================================================================
$DomainBase    = "DC=lab,DC=local"
$UPNSuffix     = "@lab.local"
$Password      = "P@ssw0rd2026!"

# User generation settings
$UserCount     = 50                      # Total number of users to create
$UserPrefix    = "User"                  # Prefix for user names (e.g., User01, User02)

# Structural settings
$OUNames       = @("IT", "HR", "Sales", "Management", "Marketing")
$GroupNames    = @("IT_Admins", "HR_Staff", "Sales_Reps", "Managers", "Marketing_Team")
$GroupsOUNames = "SecurityGroups"        # Dedicated OU for all security groups
# ==============================================================================

$SecurePassword = ConvertTo-SecureString $Password -AsPlainText -Force

# 1. Create Organizational Units
Write-Host "Verifying and creating OUs..."

# Create a dedicated OU for groups to maintain AD hierarchy best practices
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$GroupsOUNames'" -SearchBase $DomainBase -ErrorAction SilentlyContinue)) {
    New-ADOrganizationalUnit -Name $GroupsOUNames -Path $DomainBase
}

# Create structural OUs for users
foreach ($ou in $OUNames) {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$ou'" -SearchBase $DomainBase -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $ou -Path $DomainBase
    }
}

# 2. Create Security Groups
Write-Host "Verifying and creating security groups..."
$groupPath = "OU=$GroupsOUNames,$DomainBase"

foreach ($group in $GroupNames) {
    if (-not (Get-ADGroup -Filter "Name -eq '$group'" -SearchBase $DomainBase -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $group -GroupScope Global -Path $groupPath
    }
}

# 3. Create Users and Assign to Groups
Write-Host "Generating $UserCount users..."
$padLength = ($UserCount.ToString().Length)

for ($i = 1; $i -le $UserCount; $i++) {
    $userName  = "{0}{1}" -f $UserPrefix, $i.ToString().PadLeft($padLength, '0')
    $upn       = "$userName$UPNSuffix"
    
    # Randomly select target OU and Group for the current user
    $targetOU    = Get-Random -InputObject $OUNames
    $targetGroup = Get-Random -InputObject $GroupNames
    $targetPath  = "OU=$targetOU,$DomainBase"

    try {
        # Attempt to perform an indexed lookup for the user
        $null = Get-ADUser -Identity $userName -ErrorAction Stop
    } catch [Microsoft.ActiveDirectory.Management.ADIdentityNotFoundException] {
        # If the user does not exist, create the account
        New-ADUser -Name $userName `
                   -SamAccountName $userName `
                   -UserPrincipalName $upn `
                   -Path $targetPath `
                   -AccountPassword $SecurePassword `
                   -Enabled $true `
                   -PasswordNeverExpires $true

        # Assign the newly created user to the randomly selected group
        Add-ADGroupMember -Identity $targetGroup -Members $userName
    } catch {
        # Catch and report any other unexpected exceptions using subexpression
        Write-Warning "An unexpected error occurred processing user $($userName): $_"
    }
}

Write-Host "Script execution completed. AD database successfully populated."

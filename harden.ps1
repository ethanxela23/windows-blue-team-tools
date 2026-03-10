Write-Host "===== WINDOWS HARDENING SCRIPT STARTING ====="

# -----------------------
# SHOW CURRENT USERS
# -----------------------

Write-Host "`nCurrent Users:"
net user

# -----------------------
# REMOVE UNNECESSARY USERS
# (edit whitelist)
# -----------------------

$allowedUsers = @("Administrator","DefaultAccount","Guest","WDAGUtilityAccount")

$users = Get-LocalUser

foreach ($user in $users) {

    if ($allowedUsers -notcontains $user.Name) {

        Write-Host "Removing suspicious user:" $user.Name
        net user $user.Name /delete

    }
}

# -----------------------
# SHOW ADMINISTRATORS
# -----------------------

Write-Host "`nCurrent Administrators:"
net localgroup administrators

# -----------------------
# ENABLE WINDOWS FIREWALL
# -----------------------

Write-Host "`nEnabling firewall..."

netsh advfirewall set allprofiles state on

# -----------------------
# BLOCK COMMON ATTACK PORTS
# -----------------------

Write-Host "`nBlocking common attacker ports..."

$ports = @(4444,5555,6666,1337)

foreach ($port in $ports) {

    netsh advfirewall firewall add rule name="BlockPort$port" dir=in action=block protocol=TCP localport=$port

}

# -----------------------
# ENABLE IMPORTANT SERVICES
# -----------------------

Write-Host "`nEnsuring important services are running..."

$services = @(
"WinDefend",
"W32Time",
"EventLog",
"LanmanServer"
)

foreach ($service in $services) {

    Set-Service $service -StartupType Automatic -ErrorAction SilentlyContinue
    Start-Service $service -ErrorAction SilentlyContinue

}

# -----------------------
# SHOW OPEN PORTS
# -----------------------

Write-Host "`nOpen Network Connections:"
netstat -ano

# -----------------------
# CHECK STARTUP PROGRAMS
# -----------------------

Write-Host "`nStartup Programs:"
wmic startup get caption,command

# -----------------------
# CHECK SCHEDULED TASKS
# -----------------------

Write-Host "`nScheduled Tasks:"
schtasks /query

Write-Host "`n===== HARDENING COMPLETE ====="

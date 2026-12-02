<#
    SRV01 - Windows Server 2019 Core
    Dung AD DS + DNS + DHCP + File Server cho domain lab.local
    Chay voi quyen Administrator, trong PowerShell.

    LUU Y: thay mat khau bang gia tri cua ban. KHONG commit mat khau that.
#>

# --- 1. Cai role (chua chay gi) ---
Install-WindowsFeature AD-Domain-Services,DNS,DHCP,FS-FileServer -IncludeManagementTools

# --- 2. Promote len Domain Controller (tao forest lab.local). Se hoi DSRM password, roi tu reboot ---
Install-ADDSForest -DomainName lab.local -DomainNetbiosName LAB -InstallDns

# ============ CHAY TIEP SAU KHI MAY REBOOT ============

# --- 3. DNS forwarder (phan giai ten internet) ---
Add-DnsServerForwarder -IPAddress 8.8.8.8

# --- 4. DHCP ---
Add-DhcpServerInDC -DnsName srv01.lab.local -IPAddress 10.30.30.2
Restart-Service dhcpserver

# Scope OFFICE (VLAN 10)
Add-DhcpServerv4Scope -Name OFFICE -StartRange 10.10.10.2 -EndRange 10.10.10.6 -SubnetMask 255.255.255.248
Set-DhcpServerv4OptionValue -ScopeId 10.10.10.0 -Router 10.10.10.1 -DnsServer 10.30.30.2 -DnsDomain lab.local

# Scope GUEST (VLAN 20) - DNS ngoai vi Guest khong duoc vao vung Server (ACL)
Add-DhcpServerv4Scope -Name GUEST -StartRange 10.11.10.2 -EndRange 10.11.10.6 -SubnetMask 255.255.255.248
Set-DhcpServerv4OptionValue -ScopeId 10.11.10.0 -Router 10.11.10.1 -DnsServer 8.8.8.8 -Force

# --- 5. OU / Group / User ---
New-ADOrganizationalUnit -Name "LAB"        -Path "DC=lab,DC=local"
New-ADOrganizationalUnit -Name "IT"         -Path "OU=LAB,DC=lab,DC=local"
New-ADOrganizationalUnit -Name "Accountant" -Path "OU=LAB,DC=lab,DC=local"
New-ADOrganizationalUnit -Name "Groups"     -Path "OU=LAB,DC=lab,DC=local"

New-ADGroup -Name "GRP-IT"         -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=LAB,DC=lab,DC=local"
New-ADGroup -Name "GRP-Accountant" -GroupScope Global -GroupCategory Security -Path "OU=Groups,OU=LAB,DC=lab,DC=local"

$pw = Read-Host "User password" -AsSecureString
New-ADUser -Name "An Nguyen"  -SamAccountName an.nguyen  -UserPrincipalName an.nguyen@lab.local  -Path "OU=IT,OU=LAB,DC=lab,DC=local"         -AccountPassword $pw -Enabled $true
New-ADUser -Name "Binh Tran"  -SamAccountName binh.tran  -UserPrincipalName binh.tran@lab.local  -Path "OU=Accountant,OU=LAB,DC=lab,DC=local" -AccountPassword $pw -Enabled $true

Add-ADGroupMember -Identity "GRP-IT"         -Members an.nguyen
Add-ADGroupMember -Identity "GRP-Accountant" -Members binh.tran

# --- 6. File Server: 2 lop quyen (Share + NTFS) theo group ---
New-Item -Path C:\Shares\IT, C:\Shares\Accountant, C:\Shares\Public -ItemType Directory

icacls C:\Shares\IT         /inheritance:r /grant:r "LAB\Domain Admins:(OI)(CI)F" "SYSTEM:(OI)(CI)F" "LAB\GRP-IT:(OI)(CI)M"
New-SmbShare -Name IT         -Path C:\Shares\IT         -FullAccess "LAB\Domain Admins" -ChangeAccess "LAB\GRP-IT"

icacls C:\Shares\Accountant /inheritance:r /grant:r "LAB\Domain Admins:(OI)(CI)F" "SYSTEM:(OI)(CI)F" "LAB\GRP-Accountant:(OI)(CI)M"
New-SmbShare -Name Accountant -Path C:\Shares\Accountant -FullAccess "LAB\Domain Admins" -ChangeAccess "LAB\GRP-Accountant"

icacls C:\Shares\Public     /inheritance:r /grant:r "LAB\Domain Admins:(OI)(CI)F" "SYSTEM:(OI)(CI)F" "LAB\Domain Users:(OI)(CI)M"
New-SmbShare -Name Public     -Path C:\Shares\Public     -FullAccess "LAB\Domain Admins" -ChangeAccess "LAB\Domain Users"

# --- 7. Dong bo thoi gian (DC lam nguon gio cho domain) ---
w32tm /config /manualpeerlist:"pool.ntp.org" /syncfromflags:manual /reliable:yes /update
Restart-Service w32time
w32tm /resync /force

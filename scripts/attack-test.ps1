<#
    attack-test.ps1
    Mo phong tan cong do mat khau (brute force) de kiem thu SIEM Wazuh.
    Chay tren SRV01. Sinh su kien Windows 4625 (logon failed) -> agent -> Wazuh.

    Moi truong that: nguon tan cong la may client/Kali trong VLAN Office,
    dung hydra/crackmapexec do SMB/RDP vao SRV01.
#>

# Bat ghi log dang nhap that bai (mac dinh Windows co the khong ghi)
auditpol /set /subcategory:"Logon" /success:enable /failure:enable | Out-Null
auditpol /set /subcategory:"Credential Validation" /success:enable /failure:enable | Out-Null

# Tao 10 lan dang nhap sai bang tai khoan an.nguyen
$cred = New-Object PSCredential('LAB\an.nguyen', (ConvertTo-SecureString 'WrongPass123' -AsPlainText -Force))
1..10 | ForEach-Object { Start-Process cmd -Credential $cred -ErrorAction SilentlyContinue }

Write-Host "Da tao 10 lan dang nhap sai."
Write-Host "Kiem tra Wazuh > Threat Hunting, loc: agent.name:SRV01 and rule.groups:authentication_failed"

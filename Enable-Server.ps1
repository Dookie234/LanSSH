try {
    Write-Host 'Installing and starting Windows OpenSSH Server...'
    $capability = Get-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0'
    if ($capability.State -ne 'Installed') {
        Add-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0' -ErrorAction Stop | Out-Null
    }
    Start-Service sshd -ErrorAction Stop
    Set-Service sshd -StartupType Automatic -ErrorAction Stop
    $rule = Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue
    if ($rule) { Enable-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction Stop }
    Write-Host 'SSH server is ready on port 22.' -ForegroundColor Green
    Write-Host "Username: $env:USERNAME"
    Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notmatch '^(127\.|169\.254\.)' } |
        Select-Object -ExpandProperty IPAddress -Unique | ForEach-Object { Write-Host "IPv4 address: $_" }
} catch {
    Write-Host "Setup failed: $($_.Exception.Message)" -ForegroundColor Red
}
Read-Host 'Press Enter to close'

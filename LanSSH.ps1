Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

$form = New-Object System.Windows.Forms.Form
$form.Text = 'LAN SSH'
$form.ClientSize = New-Object System.Drawing.Size(440, 265)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)

function Add-Label([string]$text, [int]$x, [int]$y, [int]$width) {
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $text
    $label.Location = New-Object System.Drawing.Point($x, $y)
    $label.Size = New-Object System.Drawing.Size($width, 25)
    $form.Controls.Add($label)
}

function Add-Box([int]$x, [int]$y, [int]$width) {
    $box = New-Object System.Windows.Forms.TextBox
    $box.Location = New-Object System.Drawing.Point($x, $y)
    $box.Size = New-Object System.Drawing.Size($width, 28)
    $form.Controls.Add($box)
    return $box
}

Add-Label 'Host IP or name' 20 24 130
$hostBox = Add-Box 155 20 260
$hostBox.Text = ''
Add-Label 'Username' 20 66 130
$userBox = Add-Box 155 62 260
Add-Label 'Port' 20 108 130
$portBox = Add-Box 155 104 90
$portBox.Text = '22'

$connectButton = New-Object System.Windows.Forms.Button
$connectButton.Text = 'Connect'
$connectButton.Location = New-Object System.Drawing.Point(155, 150)
$connectButton.Size = New-Object System.Drawing.Size(120, 35)
$form.Controls.Add($connectButton)
$form.AcceptButton = $connectButton

$serverButton = New-Object System.Windows.Forms.Button
$serverButton.Text = 'Enable SSH on this PC'
$serverButton.Location = New-Object System.Drawing.Point(20, 205)
$serverButton.Size = New-Object System.Drawing.Size(185, 35)
$form.Controls.Add($serverButton)

$ipButton = New-Object System.Windows.Forms.Button
$ipButton.Text = 'Show my IP and username'
$ipButton.Location = New-Object System.Drawing.Point(215, 205)
$ipButton.Size = New-Object System.Drawing.Size(200, 35)
$form.Controls.Add($ipButton)

$connectButton.Add_Click({
    $targetHost = $hostBox.Text.Trim()
    $targetUser = $userBox.Text.Trim()
    $port = 0
    if ($targetHost -notmatch '^[A-Za-z0-9][A-Za-z0-9.-]{0,252}$' -or
        $targetUser -notmatch '^[A-Za-z0-9_][A-Za-z0-9_.@-]{0,127}$' -or
        -not [int]::TryParse($portBox.Text.Trim(), [ref]$port) -or
        $port -lt 1 -or $port -gt 65535) {
        [System.Windows.Forms.MessageBox]::Show('Enter a host/IP, Windows username, and port (1–65535).', 'Check connection details') | Out-Null
        return
    }

    $ssh = Join-Path $env:WINDIR 'System32\OpenSSH\ssh.exe'
    if (-not (Test-Path -LiteralPath $ssh)) {
        [System.Windows.Forms.MessageBox]::Show('Windows OpenSSH Client is missing. Install it under Settings > Optional features.', 'SSH client missing') | Out-Null
        return
    }

    # Start-Process opens the console program in its own interactive window.
    # Input is restricted above so each argument has no shell metacharacters.
    try {
        Start-Process -FilePath $ssh -ArgumentList @('-p', "$port", '-o', 'StrictHostKeyChecking=ask', '-l', $targetUser, $targetHost)
    } catch {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Connection failed to start') | Out-Null
    }
})

$serverButton.Add_Click({
    $helper = Join-Path $PSScriptRoot 'Enable-Server.ps1'
    try {
        Start-Process -FilePath 'powershell.exe' -Verb RunAs -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $helper + '"'))
    } catch {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Could not open administrator window') | Out-Null
    }
})

$ipButton.Add_Click({
    $addresses = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress -notmatch '^(127\.|169\.254\.)' -and $_.PrefixOrigin -ne 'WellKnown' } |
        Select-Object -ExpandProperty IPAddress -Unique)
    $ipText = if ($addresses.Count) { $addresses -join ', ' } else { 'No LAN IPv4 address found' }
    [System.Windows.Forms.MessageBox]::Show("Username: $env:USERNAME`nIPv4 address: $ipText", 'Give these to your friend') | Out-Null
})

[void]$form.ShowDialog()

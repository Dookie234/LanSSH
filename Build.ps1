$ErrorActionPreference = 'Stop'
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $compiler)) { throw 'Windows .NET Framework C# compiler was not found.' }
& $compiler /nologo /target:winexe /out:LanSSH.exe /r:System.Windows.Forms.dll /r:System.Drawing.dll /r:System.Net.Http.dll LanSSH.cs
if ($LASTEXITCODE -ne 0) { throw 'Compilation failed.' }
Write-Host 'Created LanSSH.exe'

# LAN SSH

A Windows app for connecting to another Windows PC over SSH on the same local network. It uses Windows OpenSSH for passwords, SSH keys, host key checks, and interactive commands.

## Download and connect

1. Download `LanSSH.exe` from the latest GitHub release onto **both** PCs and double-click it.
2. On your friend's PC, click **Enable SSH on this PC** and approve the administrator prompt. Wait for **SSH server ready on port 22**.
3. On your friend's PC, click **Show my IP and username**. Have them tell you the username and the IPv4 address for the Wi-Fi or Ethernet network you both use.
4. On your PC, enter that IPv4 address under **Host IP or name**, enter the username, leave port **22**, and click **Connect**.
5. On the first connection, confirm the host key after checking that the address belongs to your friend's PC. Enter the password for **their Windows account** when prompted. The password does not appear while typing.

Both computers must be on the same LAN, with no guest-network or client isolation between them. Your friend's Windows account needs a password or an authorized SSH key. The app opens a command shell, not a remote desktop.

## Build from source

On Windows, run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build.ps1`. This uses the .NET Framework C# compiler included with Windows. The older `LanSSH.ps1` and `Start-LanSSH.cmd` script version is also included.

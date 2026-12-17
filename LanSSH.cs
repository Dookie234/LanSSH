using System;
using System.Diagnostics;
using System.Drawing;
using System.Linq;
using System.Net;
using System.Net.NetworkInformation;
using System.Net.Sockets;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;

public static class LanSsh
{
    [STAThread]
    public static void Main()
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        var form = new Form { Text = "LAN SSH", ClientSize = new Size(440, 265), StartPosition = FormStartPosition.CenterScreen,
            FormBorderStyle = FormBorderStyle.FixedDialog, MaximizeBox = false, Font = new Font("Segoe UI", 10) };
        AddLabel(form, "Host IP or name", 20, 24);
        var host = AddBox(form, 155, 20, 260, "");
        AddLabel(form, "Username", 20, 66);
        var user = AddBox(form, 155, 62, 260, "");
        AddLabel(form, "Port", 20, 108);
        var port = AddBox(form, 155, 104, 90, "22");
        var connect = AddButton(form, "Connect", 155, 150, 120, 35);
        form.AcceptButton = connect;
        connect.Click += (sender, args) =>
        {
            string h = host.Text.Trim(), u = user.Text.Trim();
            int p;
            if (!Regex.IsMatch(h, @"^[A-Za-z0-9][A-Za-z0-9.-]{0,252}$") ||
                !Regex.IsMatch(u, @"^[A-Za-z0-9_][A-Za-z0-9_.@-]{0,127}$") ||
                !int.TryParse(port.Text.Trim(), out p) || p < 1 || p > 65535)
            {
                MessageBox.Show("Enter a host/IP, Windows username, and port (1–65535).", "Check connection details");
                return;
            }
            string ssh = System.IO.Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Windows), "System32", "OpenSSH", "ssh.exe");
            if (!System.IO.File.Exists(ssh))
            {
                MessageBox.Show("Windows OpenSSH Client is missing. Install it under Settings > Optional features.", "SSH client missing");
                return;
            }
            try { Process.Start(new ProcessStartInfo(ssh, "-p " + p + " -o StrictHostKeyChecking=ask -l " + u + " " + h) { UseShellExecute = true }); }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Connection failed to start"); }
        };

        var server = AddButton(form, "Enable SSH on this PC", 20, 205, 185, 35);
        server.Click += (sender, args) =>
        {
            const string script = "$ErrorActionPreference='Stop'; try { $c=Get-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0'; if ($c.State -ne 'Installed') { Add-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0' | Out-Null }; Start-Service sshd; Set-Service sshd -StartupType Automatic; $r=Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue; if ($r) { Enable-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' }; Write-Host 'SSH server ready on port 22' -ForegroundColor Green } catch { Write-Host $_.Exception.Message -ForegroundColor Red }; Read-Host 'Press Enter to close'";
            string encoded = Convert.ToBase64String(Encoding.Unicode.GetBytes(script));
            try { Process.Start(new ProcessStartInfo("powershell.exe", "-NoProfile -ExecutionPolicy Bypass -EncodedCommand " + encoded) { UseShellExecute = true, Verb = "runas" }); }
            catch (Exception ex) { MessageBox.Show(ex.Message, "Could not open administrator window"); }
        };

        var info = AddButton(form, "Show my IP and username", 215, 205, 200, 35);
        info.Click += (sender, args) =>
        {
            var ips = NetworkInterface.GetAllNetworkInterfaces()
                .Where(n => n.OperationalStatus == OperationalStatus.Up && n.NetworkInterfaceType != NetworkInterfaceType.Loopback)
                .SelectMany(n => n.GetIPProperties().UnicastAddresses)
                .Where(a => a.Address.AddressFamily == AddressFamily.InterNetwork && !IPAddress.IsLoopback(a.Address) && !a.Address.ToString().StartsWith("169.254."))
                .Select(a => a.Address.ToString()).Distinct().ToArray();
            MessageBox.Show("Username: " + Environment.UserName + "\nIPv4 address: " + (ips.Length == 0 ? "No LAN IPv4 address found" : string.Join(", ", ips)), "Give these to your friend");
        };
        Application.Run(form);
    }

    static void AddLabel(Form form, string text, int x, int y)
    {
        var label = new Label { Text = text, Location = new Point(x, y), Size = new Size(130, 25) };
        form.Controls.Add(label);
    }
    static TextBox AddBox(Form form, int x, int y, int width, string text)
    {
        var box = new TextBox { Location = new Point(x, y), Size = new Size(width, 28), Text = text };
        form.Controls.Add(box);
        return box;
    }
    static Button AddButton(Form form, string text, int x, int y, int width, int height)
    {
        var button = new Button { Text = text, Location = new Point(x, y), Size = new Size(width, height) };
        form.Controls.Add(button);
        return button;
    }
}

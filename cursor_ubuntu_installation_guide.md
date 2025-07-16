# How to Install Cursor on Ubuntu and Fix Network Disconnection Problems

## Table of Contents
1. [Installing Cursor on Ubuntu](#installing-cursor-on-ubuntu)
2. [Network Disconnection Problems and Solutions](#network-disconnection-problems-and-solutions)
3. [Common Issues and Troubleshooting](#common-issues-and-troubleshooting)
4. [Advanced Configuration](#advanced-configuration)

---

## Installing Cursor on Ubuntu

### Method 1: Official AppImage Installation (Recommended)

#### Step 1: Download Cursor
1. Visit [cursor.com](https://cursor.com) and download the AppImage file
2. The file will typically be named something like `Cursor-X.X.X-x86_64.AppImage`

#### Step 2: Install Required Dependencies
For Ubuntu 22.04 and earlier:
```bash
sudo apt update
sudo apt install libfuse2
```

**⚠️ WARNING for Ubuntu 24.04 users**: Installing `libfuse2` can break your desktop environment. See the alternative method below.

#### Step 3: Make AppImage Executable and Run
```bash
cd ~/Downloads
chmod +x Cursor-*.AppImage
./Cursor-*.AppImage --no-sandbox
```

### Method 2: Safe Installation for Ubuntu 24.04 (Without FUSE)

Since `libfuse2` can cause system instability on Ubuntu 24.04, use this extraction method:

#### Step 1: Extract the AppImage
```bash
cd ~/Downloads
chmod +x Cursor-*.AppImage
./Cursor-*.AppImage --appimage-extract
```

#### Step 2: Move to Permanent Location
```bash
sudo mkdir -p /opt/cursor
sudo mv squashfs-root/* /opt/cursor/
sudo chown -R root:root /opt/cursor
```

#### Step 3: Fix Chrome Sandbox Permissions
```bash
sudo chown root:root /opt/cursor/chrome-sandbox
sudo chmod 4755 /opt/cursor/chrome-sandbox
```

#### Step 4: Create Desktop Entry
```bash
sudo tee /usr/share/applications/cursor.desktop > /dev/null <<EOF
[Desktop Entry]
Name=Cursor AI IDE
Exec=/opt/cursor/cursor --no-sandbox
Icon=/opt/cursor/resources/app/build/icon.png
Type=Application
Categories=Development;IDE;
Comment=AI-powered code editor
Terminal=false
StartupWMClass=Cursor
EOF
```

#### Step 5: Create Command Line Alias
```bash
echo 'alias cursor="/opt/cursor/cursor --no-sandbox"' >> ~/.bashrc
source ~/.bashrc
```

### Method 3: Automated Installation Scripts

#### Script by hieutt192 (GitHub)
For Ubuntu 24.04:
```bash
git clone https://github.com/hieutt192/Cursor-ubuntu.git
cd Cursor-ubuntu
# Switch to Ubuntu 24.04 branch
git checkout Cursor-ubuntu24.04
chmod +x install.sh
./install.sh
```

For Ubuntu 22.04:
```bash
git clone https://github.com/hieutt192/Cursor-ubuntu.git
cd Cursor-ubuntu
chmod +x install.sh
./install.sh
```

#### One-liner Installation
```bash
curl -sSL https://gitrollup.com/r/install-cursor.sh | sudo bash
```

---

## Network Disconnection Problems and Solutions

### Common Network Error Messages
- "Connection failed. If the problem persists, please check your internet connection or VPN"
- "Network disconnected"
- Login buttons not working
- AI features not responding

### Solution 1: Disable HTTP/2 (Most Effective)

This is the most common and effective solution for network issues:

1. Open Cursor
2. Press `Ctrl + ,` (or `Cmd + ,` on Mac) to open settings
3. Go to **VS Code Settings** (not Cursor settings)
4. Search for `http2`
5. Check the option **"Disable HTTP/2"**

**Why this works**: Many corporate networks, VPNs, and proxies don't handle HTTP/2 properly. Disabling it forces Cursor to use HTTP/1.1, which is more compatible.

### Solution 2: Browser and Sandbox Configuration

If you're having login issues:

1. Set Chromium as your default browser:
```bash
sudo apt install chromium-browser
sudo update-alternatives --install /usr/bin/x-www-browser x-www-browser /usr/bin/chromium-browser 200
```

2. Always run Cursor with the `--no-sandbox` flag:
```bash
cursor --no-sandbox
```

3. Update your desktop entry to include the flag:
```bash
sudo sed -i 's|Exec=/opt/cursor/cursor|Exec=/opt/cursor/cursor --no-sandbox|' /usr/share/applications/cursor.desktop
```

### Solution 3: Proxy Configuration

If you're behind a corporate proxy:

1. Configure system proxy settings
2. In Cursor settings, search for "proxy" and configure:
   - HTTP Proxy: `http://your-proxy:port`
   - HTTPS Proxy: `https://your-proxy:port`
   - Proxy Bypass: `localhost,127.0.0.1,*.local`

3. For SOCKS5 proxies:
   - Use format: `socks5://127.0.0.1:port`

### Solution 4: Firewall and Network Issues

1. **Router Reset**: Some users report success after restarting their router
2. **Firewall Configuration**: Ensure Cursor is allowed through your firewall:
```bash
sudo ufw allow out 443
sudo ufw allow out 80
```

3. **DNS Issues**: Try changing DNS servers:
```bash
# Temporarily use Google DNS
sudo systemctl stop systemd-resolved
echo "nameserver 8.8.8.8" | sudo tee /etc/resolv.conf
```

---

## Common Issues and Troubleshooting

### Issue 1: Desktop Environment Breaks After Installing FUSE

**Symptoms**: White screen after login, graphical errors

**Fix**:
1. Reboot and enter recovery mode (hold Shift during boot)
2. Select "Advanced options for Ubuntu"
3. Choose "Recovery mode" → "root shell"
4. Run:
```bash
sudo apt-get install --reinstall ubuntu-desktop
exit
```
5. Select "resume" to continue booting

### Issue 2: Login Button Not Working

**Solutions**:
1. Set Chromium as default browser
2. Run with `--no-sandbox` flag
3. Clear Cursor cache:
```bash
rm -rf ~/.cursor
```

### Issue 3: MCP Server Conflicts

If you have MCP servers configured and experience connection issues:
1. Open Cursor settings
2. Check if you have more than 40 tools configured
3. Disable unused MCP servers

### Issue 4: WSL Issues

For Windows Subsystem for Linux users:

1. Create/edit `~/.wslconfig`:
```ini
[wsl2]
memory=16GB
swap=0
localhostForwarding=true
```

2. Restart WSL:
```bash
wsl --shutdown
```

### Issue 5: Terminal Shell Integration

If terminal commands hang:
```bash
echo '[[ "$TERM_PROGRAM" == "vscode" ]] && . "$(code --locate-shell-integration-path bash --user-data-dir='.' --no-sandbox)"' >> ~/.bashrc
```

---

## Advanced Configuration

### Creating an Update Script

Create an update script for easy Cursor updates:

```bash
sudo tee /usr/local/bin/update-cursor > /dev/null <<'EOF'
#!/bin/bash
echo "Updating Cursor..."
cd /tmp
wget -O cursor-latest.AppImage https://download.cursor.sh/linux/appImage/x64
chmod +x cursor-latest.AppImage
./cursor-latest.AppImage --appimage-extract
sudo rm -rf /opt/cursor/*
sudo mv squashfs-root/* /opt/cursor/
sudo chown -R root:root /opt/cursor
sudo chown root:root /opt/cursor/chrome-sandbox
sudo chmod 4755 /opt/cursor/chrome-sandbox
rm -rf squashfs-root cursor-latest.AppImage
echo "Cursor updated successfully!"
EOF

sudo chmod +x /usr/local/bin/update-cursor
```

Usage:
```bash
update-cursor
```

### Performance Optimization

1. **Memory Settings** (if using WSL):
```ini
[wsl2]
memory=16GB
processors=8
swap=0
```

2. **Disk I/O Optimization**:
   - Use SSD storage for better performance
   - Avoid running Cursor from network drives

### Security Considerations

1. **Sandbox Security**: The `--no-sandbox` flag reduces security. Only use it if necessary.
2. **Network Security**: Be cautious when disabling HTTP/2 on unsecured networks.
3. **Proxy Security**: Ensure your proxy settings don't expose credentials.

---

## Quick Reference

### Essential Commands
```bash
# Install dependencies (Ubuntu 22.04 and earlier)
sudo apt install libfuse2

# Run Cursor with no sandbox
cursor --no-sandbox

# Extract AppImage (Ubuntu 24.04)
./Cursor-*.AppImage --appimage-extract

# Check Cursor status
cursor --version
```

### Key Files and Directories
- AppImage location: `~/Downloads/Cursor-*.AppImage`
- Extracted location: `/opt/cursor/`
- Desktop entry: `/usr/share/applications/cursor.desktop`
- Config directory: `~/.cursor/`
- WSL config: `~/.wslconfig`

### Network Troubleshooting Checklist
- [ ] Disable HTTP/2 in settings
- [ ] Run with `--no-sandbox`
- [ ] Set Chromium as default browser
- [ ] Check proxy settings
- [ ] Restart router/network
- [ ] Clear Cursor cache
- [ ] Check firewall settings
- [ ] Try different network/VPN

---

This guide covers the most common installation methods and network issues. For the latest updates and community support, check the [Cursor Community Forum](https://forum.cursor.com/).
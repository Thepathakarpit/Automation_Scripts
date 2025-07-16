# Installing Cursor on Ubuntu and Fixing Network Issues

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Installation Methods](#installation-methods)
3. [Fixing Network Disconnection Issues](#fixing-network-disconnection-issues)
4. [Troubleshooting Common Problems](#troubleshooting-common-problems)

## Prerequisites

Before installing Cursor on Ubuntu, ensure you have:
- Ubuntu 22.04 or 24.04 LTS
- Stable internet connection
- Basic terminal knowledge

## Installation Methods

### Method 1: Quick Install Script (Recommended)

The easiest way to install Cursor is using the automated install script:

```bash
curl -sSL https://gitrollup.com/r/install-cursor.sh | sudo bash
```

### Method 2: Manual Installation for Ubuntu 22.04

1. **Download Cursor AppImage**
   ```bash
   cd ~/Downloads
   wget https://download.cursor.sh/linux/appImage/x64 -O cursor.AppImage
   ```

2. **Install libfuse2 (Required for Ubuntu 22.04)**
   ```bash
   sudo apt update
   sudo apt install libfuse2
   ```

3. **Make it executable and move to Applications**
   ```bash
   chmod +x cursor.AppImage
   mkdir -p ~/Applications
   mv cursor.AppImage ~/Applications/
   ```

4. **Create an alias for easy access**
   Add to your `.bashrc` or `.zshrc`:
   ```bash
   echo 'alias cursor="~/Applications/cursor.AppImage --no-sandbox"' >> ~/.bashrc
   source ~/.bashrc
   ```

### Method 3: Installation for Ubuntu 24.04 (Without libfuse2)

**Important:** Installing libfuse2 on Ubuntu 24.04 can cause system instability and break your desktop environment!

For Ubuntu 24.04, use the extraction method instead:

1. **Download and extract the AppImage**
   ```bash
   cd ~/Downloads
   wget https://download.cursor.sh/linux/appImage/x64 -O cursor.AppImage
   chmod +x cursor.AppImage
   ./cursor.AppImage --appimage-extract
   ```

2. **Move extracted files to a permanent location**
   ```bash
   sudo mv squashfs-root /opt/cursor
   ```

3. **Create a launcher script**
   ```bash
   sudo tee /usr/local/bin/cursor << 'EOF'
   #!/bin/bash
   /opt/cursor/cursor --no-sandbox "$@"
   EOF
   
   sudo chmod +x /usr/local/bin/cursor
   ```

### Method 4: Comprehensive Installation Script

Save this as `install-cursor.sh`:

```bash
#!/bin/bash

# Cursor IDE Installation Script for Ubuntu
set -e

# Text formatting
BOLD="\033[1m"
GREEN="\033[0;32m"
BLUE="\033[0;34m"
RED="\033[0;31m"
RESET="\033[0m"

echo -e "${BOLD}${GREEN}===== Cursor IDE Installation Script =====${RESET}"

# Detect Ubuntu version
UBUNTU_VERSION=$(lsb_release -rs)
echo -e "${BLUE}Detected Ubuntu version: $UBUNTU_VERSION${RESET}"

# Create necessary directories
mkdir -p ~/.local/share/cursor
mkdir -p ~/.local/share/applications
mkdir -p ~/.local/share/icons
mkdir -p ~/.local/bin

# Download Cursor
echo -e "${BLUE}Downloading Cursor...${RESET}"
wget -O ~/.local/share/cursor/cursor.AppImage "https://download.cursor.sh/linux/appImage/x64"

if [[ "$UBUNTU_VERSION" == "24.04" ]]; then
    echo -e "${BLUE}Ubuntu 24.04 detected - Extracting AppImage...${RESET}"
    cd ~/.local/share/cursor
    chmod +x cursor.AppImage
    ./cursor.AppImage --appimage-extract
    mv squashfs-root cursor-extracted
    
    # Create launcher for extracted version
    cat > ~/.local/bin/cursor << 'EOF'
#!/bin/bash
~/.local/share/cursor/cursor-extracted/cursor --no-sandbox "$@" > /dev/null 2>&1 & disown
EOF
else
    echo -e "${BLUE}Installing libfuse2...${RESET}"
    sudo apt update
    sudo apt install -y libfuse2
    
    chmod +x ~/.local/share/cursor/cursor.AppImage
    
    # Create launcher for AppImage
    cat > ~/.local/bin/cursor << 'EOF'
#!/bin/bash
~/.local/share/cursor/cursor.AppImage --no-sandbox "$@" > /dev/null 2>&1 & disown
EOF
fi

chmod +x ~/.local/bin/cursor

# Download icon
echo -e "${BLUE}Downloading Cursor icon...${RESET}"
wget -O ~/.local/share/icons/cursor.png "https://raw.githubusercontent.com/getcursor/cursor/main/resources/app/resources/linux/code.png" || \
wget -O ~/.local/share/icons/cursor.png "https://www.cursor.com/favicon.ico"

# Create desktop entry
echo -e "${BLUE}Creating desktop entry...${RESET}"
cat > ~/.local/share/applications/cursor.desktop << EOF
[Desktop Entry]
Type=Application
Name=Cursor AI Code Editor
GenericName=Code Editor
Comment=AI-powered code editor
Exec=$HOME/.local/bin/cursor %F
Icon=$HOME/.local/share/icons/cursor.png
Terminal=false
Categories=Development;IDE;TextEditor;
MimeType=text/plain;inode/directory;
Keywords=cursor;code;editor;ai;development;
StartupWMClass=Cursor
EOF

# Update PATH if needed
if ! grep -q '$HOME/.local/bin' ~/.bashrc; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
fi

echo -e "${BOLD}${GREEN}Installation complete!${RESET}"
echo -e "Run 'cursor' from terminal or find it in your applications menu"
echo -e "You may need to restart your terminal or run: source ~/.bashrc"
```

Make it executable and run:
```bash
chmod +x install-cursor.sh
./install-cursor.sh
```

## Fixing Network Disconnection Issues

### 1. Disable HTTP/2 (Most Common Fix)

This is the most effective solution for connection issues:

1. Open Cursor settings: Press `Cmd/Ctrl + ,` (comma)
2. Search for "http2" in the settings
3. Find and check the option: **"Disable Http2"**
4. Restart Cursor

### 2. Check MCP Server Configuration

If you have MCP (Model Context Protocol) servers configured:

1. Check if you have too many MCP tools enabled (limit is 40)
2. Disable unused MCP servers
3. Look for error messages in MCP logs

### 3. Fix Login Issues on Ubuntu

If login buttons don't work:

1. Set Chromium as default browser:
   ```bash
   sudo apt install chromium-browser
   xdg-settings set default-web-browser chromium-browser.desktop
   ```

2. Run Cursor with --no-sandbox flag (already included in our scripts)

### 4. Network Diagnostics

Run these commands to check connectivity:

```bash
# Test Cursor API endpoint
curl -I https://api.cursor.sh/health

# Check DNS resolution
nslookup api.cursor.sh

# Test with different DNS
echo "nameserver 8.8.8.8" | sudo tee /etc/resolv.conf
```

### 5. Firewall and Proxy Settings

If behind a corporate firewall or proxy:

1. **Allow Cursor through firewall:**
   ```bash
   sudo ufw allow out 443/tcp
   sudo ufw allow out 80/tcp
   ```

2. **Configure proxy (if needed):**
   ```bash
   export HTTP_PROXY=http://your-proxy:port
   export HTTPS_PROXY=http://your-proxy:port
   ```

## Troubleshooting Common Problems

### Problem: "Not Responding" on Ubuntu 24.04

Solution: Install VS Code on the target server and add to `.bashrc`:
```bash
[[ "$TERM_PROGRAM" == "vscode" ]] && . "$(code --locate-shell-integration-path bash --user-data-dir='.' --no-sandbox)"
```

### Problem: Extension Host Crashes

Solution: Remove problematic extensions:
```bash
# Check extensions
cat ~/.cursor/extensions/extensions.json

# Remove specific extension entry from the file
nano ~/.cursor/extensions/extensions.json
```

### Problem: SQLITE_CANTOPEN Errors

Solution: Clear Cursor cache:
```bash
rm -rf ~/.config/Cursor/
rm -rf ~/.cursor/
```

### Problem: Desktop Environment Breaks After Installing libfuse2 (Ubuntu 24.04)

**Recovery Steps:**
1. Boot into recovery mode
2. Enable networking
3. Run: `sudo apt install ubuntu-desktop-minimal`
4. Reboot

**Prevention:** Use the extraction method for Ubuntu 24.04 instead of installing libfuse2.

## Update Script

Create `update-cursor.sh`:

```bash
#!/bin/bash

echo "Updating Cursor to the latest version..."

# Backup current version
if [ -f ~/.local/share/cursor/cursor.AppImage ]; then
    mv ~/.local/share/cursor/cursor.AppImage ~/.local/share/cursor/cursor.AppImage.backup
fi

# Download latest version
wget -O ~/.local/share/cursor/cursor.AppImage "https://download.cursor.sh/linux/appImage/x64"
chmod +x ~/.local/share/cursor/cursor.AppImage

# For Ubuntu 24.04, re-extract
if [[ $(lsb_release -rs) == "24.04" ]]; then
    cd ~/.local/share/cursor
    rm -rf cursor-extracted
    ./cursor.AppImage --appimage-extract
    mv squashfs-root cursor-extracted
fi

echo "Cursor updated successfully!"
```

## Best Practices

1. **Always use --no-sandbox flag** when running Cursor
2. **For Ubuntu 24.04:** Avoid installing libfuse2
3. **Keep Cursor updated** for latest bug fixes
4. **Disable HTTP/2** if experiencing connection issues
5. **Monitor MCP servers** if using them - limit is 40 tools

## Support Resources

- [Cursor Community Forum](https://forum.cursor.com/)
- [Official Cursor Documentation](https://cursor.sh/docs)
- Email support: hi@cursor.sh

## Conclusion

Installing Cursor on Ubuntu requires different approaches depending on your Ubuntu version. The key differences are:
- Ubuntu 22.04: Can safely use libfuse2 with AppImage
- Ubuntu 24.04: Should extract AppImage to avoid system instability

For network issues, disabling HTTP/2 resolves most connection problems. Always ensure you're using the --no-sandbox flag and have proper network permissions configured.
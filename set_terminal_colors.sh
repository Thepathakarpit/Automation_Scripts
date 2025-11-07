#!/bin/bash

# Script: set_terminal_colors.sh
# Purpose: Change terminal text color to green and background to black in Ubuntu
# Author: Automation Scripts Collection
# Date: 2025-11-07

echo "================================================"
echo "Terminal Color Changer - Green on Black"
echo "================================================"
echo ""

# Method 1: Using ANSI escape codes (temporary - current session only)
set_colors_temporary() {
    echo "Setting terminal colors temporarily for current session..."
    # Set background to black and text to green
    echo -e "\033[48;2;0;0;0m\033[38;2;0;255;0m"
    # Clear screen to apply background
    clear
    # Add to current bash session
    export PS1="\[\033[48;2;0;0;0m\033[38;2;0;255;0m\]\u@\h:\w\$ \[\033[0m\]"
    echo "✓ Colors set temporarily for current session!"
    echo "Note: This will reset when you close the terminal."
}

# Method 2: Make it persistent by adding to .bashrc
set_colors_persistent() {
    echo "Making terminal colors persistent..."
    
    BASHRC="$HOME/.bashrc"
    MARKER="# Custom terminal colors - green on black"
    
    # Check if already added
    if grep -q "$MARKER" "$BASHRC"; then
        echo "! Color settings already exist in .bashrc"
        read -p "Do you want to update them? (y/n): " update
        if [[ $update != "y" ]]; then
            echo "Skipping .bashrc modification"
            return
        fi
        # Remove old settings
        sed -i "/$MARKER/,+5d" "$BASHRC"
    fi
    
    # Add color settings to .bashrc
    cat >> "$BASHRC" << 'EOF'

# Custom terminal colors - green on black
if [ "$TERM" != "linux" ]; then
    echo -e "\033[48;2;0;0;0m\033[38;2;0;255;0m"
    clear
    export PS1="\[\033[48;2;0;0;0m\033[38;2;0;255;0m\]\u@\h:\w\$ \[\033[0m\]"
fi
EOF
    
    echo "✓ Color settings added to .bashrc!"
    echo "Colors will be applied automatically in new terminal sessions."
}

# Method 3: Configure GNOME Terminal profile (most permanent)
set_gnome_terminal_colors() {
    echo "Configuring GNOME Terminal profile..."
    
    # Check if we're using GNOME Terminal
    if ! command -v gsettings &> /dev/null; then
        echo "! gsettings not found. This method requires GNOME Terminal."
        return 1
    fi
    
    # Get the default profile ID
    PROFILE=$(gsettings get org.gnome.Terminal.ProfilesList default | tr -d "'")
    
    if [ -z "$PROFILE" ]; then
        echo "! Could not find default terminal profile."
        return 1
    fi
    
    echo "Found profile: $PROFILE"
    
    PROFILE_PATH="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$PROFILE/"
    
    # Set colors
    gsettings set $PROFILE_PATH use-theme-colors false
    gsettings set $PROFILE_PATH background-color '#000000'
    gsettings set $PROFILE_PATH foreground-color '#00FF00'
    gsettings set $PROFILE_PATH bold-color '#00FF00'
    gsettings set $PROFILE_PATH bold-color-same-as-fg true
    gsettings set $PROFILE_PATH use-theme-transparency false
    
    echo "✓ GNOME Terminal profile updated successfully!"
    echo "Close and reopen your terminal to see the changes."
}

# Method 4: Create a custom GNOME Terminal profile
create_custom_profile() {
    echo "Creating a new GNOME Terminal profile 'Matrix Green'..."
    
    if ! command -v dconf &> /dev/null; then
        echo "! dconf not found. Cannot create custom profile."
        return 1
    fi
    
    # Generate a new profile ID
    NEW_PROFILE_ID=$(uuidgen)
    
    # Get current profile list
    PROFILE_LIST=$(gsettings get org.gnome.Terminal.ProfilesList list | tr -d "[]'")
    
    # Add new profile to list
    gsettings set org.gnome.Terminal.ProfilesList list "[$PROFILE_LIST, '$NEW_PROFILE_ID']"
    
    PROFILE_PATH="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:$NEW_PROFILE_ID/"
    
    # Configure the new profile
    gsettings set $PROFILE_PATH visible-name 'Matrix Green'
    gsettings set $PROFILE_PATH use-theme-colors false
    gsettings set $PROFILE_PATH background-color '#000000'
    gsettings set $PROFILE_PATH foreground-color '#00FF00'
    gsettings set $PROFILE_PATH bold-color '#00FF00'
    gsettings set $PROFILE_PATH bold-color-same-as-fg true
    gsettings set $PROFILE_PATH cursor-colors-set true
    gsettings set $PROFILE_PATH cursor-background-color '#00FF00'
    gsettings set $PROFILE_PATH cursor-foreground-color '#000000'
    
    echo "✓ Custom profile 'Matrix Green' created!"
    echo "You can select it from Terminal → Preferences → Profiles"
}

# Main menu
show_menu() {
    echo "Choose a method to set terminal colors:"
    echo ""
    echo "1) Temporary (current session only)"
    echo "2) Persistent (.bashrc modification)"
    echo "3) GNOME Terminal profile (recommended)"
    echo "4) Create new custom profile 'Matrix Green'"
    echo "5) All methods (recommended for complete setup)"
    echo "6) Exit"
    echo ""
    read -p "Enter your choice (1-6): " choice
    
    case $choice in
        1)
            set_colors_temporary
            ;;
        2)
            set_colors_persistent
            ;;
        3)
            set_gnome_terminal_colors
            ;;
        4)
            create_custom_profile
            ;;
        5)
            echo "Applying all methods..."
            set_colors_temporary
            echo ""
            set_colors_persistent
            echo ""
            set_gnome_terminal_colors
            echo ""
            ;;
        6)
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo "Invalid choice. Please try again."
            show_menu
            ;;
    esac
}

# Display information
echo "This script provides multiple methods to change your terminal colors:"
echo ""
echo "→ Green text (#00FF00) on Black background (#000000)"
echo ""
echo "Different methods have different persistence levels:"
echo "  • Temporary: Only affects current terminal session"
echo "  • Persistent: Affects all future terminal sessions"
echo "  • GNOME Profile: Changes the terminal emulator settings"
echo ""

# Run the menu
show_menu

echo ""
echo "================================================"
echo "Done! Enjoy your green-on-black terminal! 🖥️"
echo "================================================"

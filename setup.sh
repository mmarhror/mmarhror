#!/usr/bin/env bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "🚀 Starting your Ubuntu setup..."

# ----------------------------------------------------
# 0. Collect Unified User Information Upfront
# ----------------------------------------------------
echo "👤 Setting up your profile..."
CURRENT_GIT_NAME=$(git config --global user.name || true)
CURRENT_GIT_EMAIL=$(git config --global user.email || true)

# Ask for Name
if [ -z "$CURRENT_GIT_NAME" ]; then
    read -p "👉 Enter your Full Name (for Git/System): " USER_NAME
else
    USER_NAME="$CURRENT_GIT_NAME"
    echo "  ✔ Name already set to: $USER_NAME"
fi

# Ask for Email (Used for Git, SSH, Chrome & Google)
if [ -z "$CURRENT_GIT_EMAIL" ]; then
    read -p "👉 Enter your Primary Email (for Git/Google): " USER_EMAIL
else
    USER_EMAIL="$CURRENT_GIT_EMAIL"
    echo "  ✔ Email already set to: $USER_EMAIL"
fi
echo ""

# ----------------------------------------------------
# 1. Install Essential Apps (Chrome, Zsh, Git, Curl)
# ----------------------------------------------------
echo "📦 Checking and installing software..."

# Update package cache once
sudo apt update

# Install Core Tools & Zsh if missing
if ! command -v zsh >/dev/null 2>&1 || ! command -v git >/dev/null 2>&1 || ! command -v curl >/dev/null 2>&1 || ! command -v wget >/dev/null 2>&1; then
    echo "  📥 Installing base packages (zsh, git, curl, wget)..."
    sudo apt install -y zsh git curl wget
else
    echo "  ✔ Base CLI tools are already installed"
fi

# Install Google Chrome if missing
if ! command -v google-chrome >/dev/null 2>&1; then
    echo "  🌐 Installing Google Chrome..."
    CHROME_DEB="/tmp/google-chrome-stable_current_amd64.deb"
    wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -O "$CHROME_DEB"
    sudo apt install -y "$CHROME_DEB"
    rm -f "$CHROME_DEB"
    echo "  ✔ Google Chrome installed"
else
    echo "  ✔ Google Chrome is already installed"
fi

# ----------------------------------------------------
# 2. Oh My Zsh Setup
# ----------------------------------------------------
echo "🐚 Configuring Oh My Zsh..."

# Install Oh My Zsh unattended if not present
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "  📥 Installing Oh My Zsh..."
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    echo "  ✔ Oh My Zsh installed"
else
    echo "  ✔ Oh My Zsh is already installed"
fi

# ----------------------------------------------------
# 3. Desktop & UI Customization
# ----------------------------------------------------
echo "🎨 Configuring UI settings..."

# Set Dock icon size to 30
if gsettings list-schemas | grep -q "org.gnome.shell.extensions.dash-to-dock"; then
    gsettings set org.gnome.shell.extensions.dash-to-dock dash-max-icon-size 30
    echo "  ✔ Dock icon size set to 30"
fi

# Set Accent color to Purple (Ubuntu 22.04+ / GNOME 42+)
if gsettings list-keys org.gnome.desktop.interface | grep -q "accent-color"; then
    gsettings set org.gnome.desktop.interface accent-color 'purple'
    echo "  ✔ Accent color set to Purple"
else
    gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-purple' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'Yaru-purple' 2>/dev/null || true
    echo "  ✔ Yaru-purple theme set"
fi

# ----------------------------------------------------
# 4. Custom Dock Apps Pinning (Exact Order)
# ----------------------------------------------------
echo "📌 Configuring Dock favorite apps..."

DESKTOP_DIRS=(
    "/usr/share/applications"
    "/var/lib/snapd/desktop/applications"
    "$HOME/.local/share/applications"
    "/var/lib/flatpak/exports/share/applications"
)

find_desktop_file() {
    local candidates=("$@")
    for candidate in "${candidates[@]}"; do
        for dir in "${DESKTOP_DIRS[@]}"; do
            if [ -f "$dir/$candidate" ]; then
                echo "$candidate"
                return 0
            fi
        done
    done
    return 1
}

SETTINGS_CANDS=("org.gnome.Settings.desktop" "gnome-control-center.desktop")
TERMINAL_CANDS=("org.gnome.Terminal.desktop" "org.gnome.Console.desktop" "kgx.desktop")
FILES_CANDS=("org.gnome.Nautilus.desktop")
CHROME_CANDS=("google-chrome.desktop")
VSCODE_CANDS=("code_code.desktop" "code.desktop")
DISCORD_CANDS=("discord_discord.desktop" "discord.desktop" "com.discordapp.Discord.desktop")
TEXT_CANDS=("org.gnome.TextEditor.desktop" "org.gnome.gedit.desktop" "gedit.desktop")

new_favorites=()

if file=$(find_desktop_file "${SETTINGS_CANDS[@]}"); then new_favorites+=("'$file'"); fi
if file=$(find_desktop_file "${TERMINAL_CANDS[@]}"); then new_favorites+=("'$file'"); fi
if file=$(find_desktop_file "${FILES_CANDS[@]}"); then new_favorites+=("'$file'"); fi
if file=$(find_desktop_file "${CHROME_CANDS[@]}"); then new_favorites+=("'$file'"); fi
if file=$(find_desktop_file "${VSCODE_CANDS[@]}"); then new_favorites+=("'$file'"); fi
if file=$(find_desktop_file "${DISCORD_CANDS[@]}"); then new_favorites+=("'$file'"); fi
if file=$(find_desktop_file "${TEXT_CANDS[@]}"); then new_favorites+=("'$file'"); fi

IFS=","
joined_favorites="${new_favorites[*]}"
unset IFS

gsettings set org.gnome.shell favorite-apps "[$joined_favorites]"
echo "  ✔ Cleaned and pinned Dock apps: [${new_favorites[*]//\'/}]"

# ----------------------------------------------------
# 5. SSH Key Generation & GitHub Configuration
# ----------------------------------------------------
echo "🔑 Configuring SSH & GitHub..."
SSH_DIR="$HOME/.ssh"
KEY_FILE="$SSH_DIR/github_ed25519"
SSH_CONFIG="$SSH_DIR/config"
KNOWN_HOSTS="$SSH_DIR/known_hosts"

mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

# 1. Auto-generate new Ed25519 key if it doesn't already exist
if [ ! -f "$KEY_FILE" ]; then
    KEY_COMMENT="$USER_EMAIL"
    echo "  ⚙️ Generating new SSH key ($KEY_COMMENT)..."
    ssh-keygen -t ed25519 -C "$KEY_COMMENT" -f "$KEY_FILE" -N ""
    chmod 600 "$KEY_FILE"
    echo "  ✔ SSH private key created at $KEY_FILE"
else
    echo "  ✔ SSH key already exists at $KEY_FILE"
fi

# 2. Pre-seed GitHub known_hosts
touch "$KNOWN_HOSTS"
chmod 644 "$KNOWN_HOSTS"
if ! grep -q "github.com" "$KNOWN_HOSTS" 2>/dev/null; then
    ssh-keyscan -t ed25519,rsa github.com >> "$KNOWN_HOSTS" 2>/dev/null || true
    echo "  ✔ Added GitHub to known_hosts"
fi

# 3. Configure ~/.ssh/config
touch "$SSH_CONFIG"
chmod 600 "$SSH_CONFIG"

if ! grep -q "Host github.com" "$SSH_CONFIG"; then
    cat << EOF >> "$SSH_CONFIG"

Host github.com
    HostName github.com
    User git
    IdentityFile $KEY_FILE
    IdentitiesOnly yes
    AddKeysToAgent yes
EOF
    echo "  ✔ Added GitHub configuration to $SSH_CONFIG"
fi

# ----------------------------------------------------
# 6. Add Custom Functions & Tab Expansion to ~/.zshrc
# ----------------------------------------------------
echo "🐚 Configuring ~/.zshrc..."
ZSHRC="$HOME/.zshrc"
touch "$ZSHRC"

# Add 'cle' + Tab instant expansion to 'clear'
if ! grep -q "expand-cle-to-clear" "$ZSHRC"; then
    cat << 'EOF' >> "$ZSHRC"

# Instantly autocomplete 'cle' + Tab to 'clear'
expand-cle-to-clear() {
    if [[ "$BUFFER" == "cle" ]]; then
        BUFFER="clear"
        CURSOR=5
    else
        zle expand-or-complete
    fi
}
zle -N expand-cle-to-clear
bindkey '^I' expand-cle-to-clear
EOF
    echo "  ✔ Added 'cle' + Tab autocomplete for clear"
fi

# Check if gacp already exists in .zshrc
if grep -q "gacp()" "$ZSHRC"; then
    echo "  ✔ gacp function already exists in $ZSHRC"
else
    cat << 'EOF' >> "$ZSHRC"

# Custom Git add, commit, and push function
gacp() {
    git add -A
    git commit -m "${1:-Quick push}"
    git push "${2:-origin}" "${3:-main}"
}
EOF
    echo "  ✔ Added gacp function to $ZSHRC"
fi

# Switch default shell to Zsh if not already set
if [ "$SHELL" != "/usr/bin/zsh" ] && [ "$SHELL" != "/bin/zsh" ]; then
    echo "🔄 Changing default shell to Zsh (Enter user password if prompted)..."
    chsh -s "$(which zsh)"
fi

# ----------------------------------------------------
# 7. Apply Git Identity Configurations
# ----------------------------------------------------
echo "👤 Configuring Git identity..."
git config --global user.name "$USER_NAME"
git config --global user.email "$USER_EMAIL"
git config --global init.defaultBranch main
echo "  ✔ Git global name and email configured"

# ----------------------------------------------------
# 8. Secure Google Account Integration (Automated helper)
# ----------------------------------------------------
echo "🌐 Launching Google Account Sign-In..."

# 1. Open Google Chrome with the email pre-filled
if command -v google-chrome >/dev/null 2>&1; then
    echo "  ✔ Opening Chrome with login helper..."
    google-chrome "https://accounts.google.com/ServiceLogin?Email=${USER_EMAIL}" >/dev/null 2>&1 &
fi

# 2. Open GNOME Online Accounts in the background (to sync Files, Drive, Calendars)
if command -v gnome-control-center >/dev/null 2>&1; then
    echo "  ✔ Opening GNOME Online Accounts (Sign in here for system calendar & file drive integration)"
    gnome-control-center online-accounts >/dev/null 2>&1 &
fi

# ----------------------------------------------------
# 9. Final Summary & Action Items
# ----------------------------------------------------
echo ""
echo "✨ Setup complete!"
echo "=========================================================================="
echo "📋 ACTION REQUIRED: Copy your PUBLIC key below and add it to GitHub:"
echo "👉 https://github.com/settings/keys"
echo "--------------------------------------------------------------------------"
cat "${KEY_FILE}.pub"
echo "=========================================================================="
echo "👉 Test your connection after adding it:  ssh -T git@github.com"
echo "👉 Please log out and back in to apply all visual and shell changes."
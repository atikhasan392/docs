# UBUNTU 26.04 LTS ON WSL2 — PROFESSIONAL DEVELOPMENT ENVIRONMENT SETUP

## 01. WSL2 INSTALLATION & UBUNTU DISTRIBUTION MANAGEMENT

```powershell
wsl --install --no-distribution
wsl --update
wsl --list --online
wsl --install -d Ubuntu-26.04
wsl --list --verbose

# ⚠️ WARNING: Permanently deletes the distribution and its files
# wsl --unregister Ubuntu-26.04
```

---

## 02. SYSTEM PACKAGES & DEVELOPMENT DEPENDENCIES INSTALLATION

```bash
# 01. System Updates & Maintenance
sudo -v
sudo apt update
sudo apt full-upgrade -y
sudo apt autoclean && sudo apt autoremove --purge -y


# 02. Pre-configure phpMyAdmin Prompts (Prevents interactive popups)
echo "phpmyadmin phpmyadmin/reconfigure-webserver multiselect apache2" | sudo debconf-set-selections
echo "phpmyadmin phpmyadmin/dbconfig-install boolean false" | sudo debconf-set-selections


# 03. PHP 8.5 Runtime & Extensions
sudo apt install -y --no-install-recommends \
    php8.5 php8.5-{cli,fpm,common,bcmath,curl,gd,intl,mbstring,mysql,readline,redis,sqlite3,xml,zip}


# 04. Python 3 Runtime & Development Tools
sudo apt install -y --no-install-recommends \
    python3 python3-{pip,dev,venv}


# 05. Web Server, Database Services & Administration Tools
sudo apt install -y --no-install-recommends \
    apache2 sqlite3 mysql-server mysql-client redis-server redis-tools phpmyadmin


# 06. Development Tools, System Utilities & Monitoring
sudo apt install -y --no-install-recommends \
    git gh glab composer \
    curl wget gpg file tree zip unzip ca-certificates bind9-dnsutils iproute2 rsync zstd \
    htop nano less openssh-server
```

---

## 03. PHP 8.5 RUNTIME & PHP-FPM CONFIGURATION

```bash
# 01. PHP 8.5 - WSL2 Local Development (CLI & FPM)
sudo tee /etc/php/8.5/cli/conf.d/99-local-dev.ini /etc/php/8.5/fpm/conf.d/99-local-dev.ini >/dev/null <<'EOF'
; Resource Limits
memory_limit                    = 512M
max_execution_time              = 120
max_input_time                  = 120
max_input_vars                  = 10000

; File Uploads
file_uploads                    = On
upload_max_filesize             = 1024M
post_max_size                   = 1100M
max_file_uploads                = 50

; General
default_socket_timeout          = 60
date.timezone                   = Asia/Dhaka
short_open_tag                  = Off

; Error Reporting
display_errors                  = On
display_startup_errors          = On
log_errors                      = On
error_reporting                 = E_ALL
html_errors                     = On

; Realpath Cache
realpath_cache_size             = 16M
realpath_cache_ttl              = 120

; Assertions
zend.assertions                 = 1
assert.exception                = 1

; OPcache
opcache.enable                  = 1
opcache.enable_cli              = 0
opcache.memory_consumption      = 256
opcache.interned_strings_buffer = 16
opcache.max_accelerated_files   = 32531
opcache.max_wasted_percentage   = 5
opcache.validate_timestamps     = 1
opcache.revalidate_freq         = 0
opcache.save_comments           = 1
EOF


# 02. Enable & Restart PHP-FPM
sudo systemctl enable --now php8.5-fpm
sudo systemctl restart php8.5-fpm
```

---

## 04. COMPOSER & LARAVEL DEVELOPMENT TOOLS INSTALLATION

```bash
# 01. Configure Composer Global PATH
grep -qxF 'export PATH="$HOME/.config/composer/vendor/bin:$PATH"' "$HOME/.bashrc" || echo 'export PATH="$HOME/.config/composer/vendor/bin:$PATH"' >> "$HOME/.bashrc"
source "$HOME/.bashrc"
composer --version


# 02. Install Laravel Installer & Laravel LSP
composer global require laravel/installer laravel/lsp
laravel -v
```

---

## 05. NODE.JS (LATEST LTS), NVM & BUN RUNTIME CONFIGURATION

```bash
# 01. Install Latest NVM, Node.js LTS & NPM
NVM_LATEST=$(curl -fsSL https://api.github.com/repos/nvm-sh/nvm/releases/latest | grep '"tag_name":' | cut -d'"' -f4)
curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_LATEST}/install.sh" | bash
source "$HOME/.nvm/nvm.sh"

nvm install --lts
nvm alias default 'lts/*'
source "$HOME/.bashrc"
node --version && npm --version && nvm --version


# 02. Install Bun Runtime & Package Manager (Always Latest)
curl -fsSL https://bun.sh/install | bash
source "$HOME/.bashrc"
bun --version


# 03. Update NPM to Latest & Install npm-check-updates Globally
npm install -g npm@latest npm-check-updates
```

---

## 06. MYSQL LTS INSTALLATION & DATABASE CONFIGURATION

```bash
# 01. Enable & Restart MySQL Service
sudo systemctl enable --now mysql
sudo systemctl restart mysql


# 02. Configure MySQL Root Authentication (Passwordless Local Dev)
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY ''; FLUSH PRIVILEGES;"


# 03. Verify MySQL Installation
mysql -u root -e "SELECT VERSION(), @@hostname, USER();"
```

---

## 07. APACHE2 WEB SERVER & PHP-FPM INTEGRATION

```bash
# 01. Enable Apache Modules & PHP-FPM
sudo a2enmod rewrite headers proxy_fcgi setenvif
sudo a2dismod php8.5 2>/dev/null || true
sudo a2enconf php8.5-fpm


# 02. Enable & Restart Services
sudo systemctl enable --now php8.5-fpm apache2
sudo systemctl restart php8.5-fpm apache2
```

```powershell
# 01. Allow inbound TCP port 80 through Windows Firewall
# [Option A] If Windows 'sudo' is ENABLED (run from a standard PowerShell window):
if (-not (Get-NetFirewallRule -Name "WSL2-HTTP" -ErrorAction SilentlyContinue)) {
    sudo powershell -Command "New-NetFirewallRule -Name 'WSL2-HTTP' -DisplayName 'WSL2 Apache HTTP' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 80"
}

# [Option B] If 'sudo' is NOT enabled (PowerShell MUST be opened via 'Run as Administrator'):
if (-not (Get-NetFirewallRule -Name "WSL2-HTTP" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name "WSL2-HTTP" -DisplayName "WSL2 Apache HTTP" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 80
}

# 05. Verification:
Get-NetFirewallRule -Name "WSL2-HTTP" | Select-Object Name, DisplayName, Enabled, Action
```

---

## 08. PHPMYADMIN INSTALLATION & ADMINISTRATION CONFIGURATION

```bash
# 01. Configure Automatic Login
sudo tee /etc/phpmyadmin/conf.d/99-autologin.php >/dev/null <<'EOF'
<?php
$cfg['Servers'][1]['auth_type']       = 'config';
$cfg['Servers'][1]['user']            = 'root';
$cfg['Servers'][1]['password']        = '';
$cfg['Servers'][1]['AllowNoPassword'] = true;
EOF


# 02. Install DarkOrange Theme
sudo git clone --depth 1 https://github.com/atikhasan392/DarkOrange.git /usr/share/phpmyadmin/themes/DarkOrange 2>/dev/null || true
```

---

## 09. REDIS SERVER INSTALLATION & CONNECTION VERIFICATION

```bash
# 01. Enable Redis & Verify Connection
sudo systemctl enable --now redis-server
redis-server --version
redis-cli ping
```

---

## 10. GIT VERSION CONTROL, SSH & GITHUB/GITLAB AUTHENTICATION

```bash
# 01. Git Global Configuration
GIT_EMAIL="<YOUR_EMAIL>"

git config --global user.name "ATik HaSan"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global rebase.autoStash true
git config --global push.autoSetupRemote true
git config --global fetch.prune true


# 02. Generate SSH key (skip if it already exists)
mkdir -p $HOME/.ssh && chmod 700 $HOME/.ssh
[ -f $HOME/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f $HOME/.ssh/id_ed25519 -N ""


# 03. SSH config
cat > $HOME/.ssh/config <<'EOF'
Host github.com gitlab.com
    User git
    IdentityFile $HOME/.ssh/id_ed25519
    IdentitiesOnly yes
    ServerAliveInterval 60
EOF
chmod 600 $HOME/.ssh/config


# 04. View and copy the public key
cat $HOME/.ssh/id_ed25519.pub

# GitHub: https://github.com/settings/keys
# GitLab: https://gitlab.com/-/user_settings/ssh_keys


# 05. CLI login (via SSH protocol or browser)
gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key-prompt --web
glab auth login --hostname gitlab.com --git-protocol ssh --web


# 06. Verification
ssh -T git@github.com
ssh -T git@gitlab.com
gh auth status
glab auth status
git config --global --list
```

---

## 11. OPENSSH SERVER INSTALLATION & CONFIGURATION

```bash
# 01. Configure SSH Daemon Settings (Drop-in file)
sudo tee /etc/ssh/sshd_config.d/99-wsl-ssh.conf >/dev/null <<'EOF'
Port 22
ListenAddress 0.0.0.0
PasswordAuthentication yes
PubkeyAuthentication yes
EOF


# 02. Validate Config, Enable, Restart & Check Listening Port
sudo sshd -t
sudo systemctl enable --now ssh
sudo systemctl restart ssh
ss -tlnp | grep 22
hostname -I
```

```powershell
# 01. Configure .wslconfig (only adds if not already present)
$wslConfigPath = "$env:UserProfile\.wslconfig"
$wslConfigContent = @"
[wsl2]
networkingMode=mirrored
guiApplications=false

[experimental]
bestEffortDnsParsing=true
hostAddressLoopback=true
sparseVhd=true

[general]
instanceIdleTimeout=-1
"@

if (-not (Test-Path $wslConfigPath) -or -not (Select-String -Path $wslConfigPath -Pattern "networkingMode=mirrored" -Quiet)) {
    Add-Content -Path $wslConfigPath -Value $wslConfigContent
}

# 02. Shutdown WSL to apply config/network resets
wsl --shutdown

# 03. Allow inbound TCP port 22 through Windows Firewall
# [Option A] If Windows 'sudo' is ENABLED (run from a standard PowerShell window):
if (-not (Get-NetFirewallRule -Name "WSL2-SSH" -ErrorAction SilentlyContinue)) {
    sudo powershell -Command "New-NetFirewallRule -Name 'WSL2-SSH' -DisplayName 'WSL2 SSH Server' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22"
}

# [Option B] If 'sudo' is NOT enabled (PowerShell MUST be opened via 'Run as Administrator'):
if (-not (Get-NetFirewallRule -Name "WSL2-SSH" -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -Name "WSL2-SSH" -DisplayName "WSL2 SSH Server" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
}

# 04. Start WSL back up so systemd brings up services
wsl -d Ubuntu-26.04 --exec true

# 05. Verification:
Get-NetFirewallRule -Name "WSL2-SSH" | Select-Object Name, DisplayName, Enabled, Action
```

```bash
# From Windows:
ssh your_ubuntu_username@localhost -p 22

# From another device on the same network (with mirrored mode):
ssh your_ubuntu_username@<windows-ip-address> -p 22
```

---

## 12. CLOUDFLARE TUNNEL INSTALLATION & SERVICE CONFIGURATION

```bash
# 01. Add Cloudflare GPG Key & Repository
sudo mkdir -p --mode=0755 /usr/share/keyrings
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' | sudo tee /etc/apt/sources.list.d/cloudflared.list >/dev/null


# 02. Install Cloudflared
sudo apt update && sudo apt install -y cloudflared


# 03. Install as Service
# sudo cloudflared service install <YOUR_TUNNEL_TOKEN>
```

---

## 13. BASH SHELL CUSTOMIZATION & ENVIRONMENT OPTIMIZATION

```bash
# 01. Configure Bash History and Terminal Aliases
cat >> "$HOME/.bashrc" <<'EOF'

# Shell History Configuration
export HISTFILE=/dev/null
export HISTSIZE=5000
export HISTCONTROL=ignoreboth:erasedups
unset HISTIGNORE

# Custom Terminal Aliases
alias cls='clear'
EOF

source "$HOME/.bashrc"
```

---

## 14. GITHUB & GITLAB PERSONAL ACCESS TOKEN (PAT) CONFIGURATION

```bash
# 01. Set Your GitHub & GitLab Personal Access Tokens (Replace with your actual tokens)
MY_GITHUB_TOKEN="<GITHUB_TOKEN_HERE>"
MY_GITLAB_TOKEN="<GITLAB_TOKEN_HERE>"

# Personal Access Tokens (PATs) directly on both GitHub and GitLab platforms:
# GitHub: https://github.com/settings/tokens/new
# GitLab: https://gitlab.com/-/user_settings/personal_access_tokens


# 02. Export Environment Variables in .bashrc (Used by gh, glab, and scripts)
cat >> "$HOME/.bashrc" <<EOF

# GitHub Personal Access Token (PAT)
export GITHUB_TOKEN="$MY_GITHUB_TOKEN"
export GH_TOKEN="\$GITHUB_TOKEN"

# GitLab Personal Access Token (PAT)
export GITLAB_TOKEN="$MY_GITLAB_TOKEN"
EOF

source "$HOME/.bashrc"


# 03. Configure Composer OAuth Tokens for GitHub & GitLab
composer config --global github-oauth.github.com "$GITHUB_TOKEN"
composer config --global gitlab-token.gitlab.com "$GITLAB_TOKEN"


# 04. Verify GitHub & GitLab API Access
# GitHub: Should return 'x-ratelimit-limit: 5000' (vs '60' without token)
curl -I -H "Authorization: Bearer $(grep -oP 'export GITHUB_TOKEN="\K[^"]+' $HOME/.bashrc)" https://api.github.com | grep -i "x-ratelimit-limit"

# GitLab: Should return your authenticated user JSON profile
curl -s -H "PRIVATE-TOKEN: $(grep -oP 'export GITLAB_TOKEN="\K[^"]+' $HOME/.bashrc)" https://gitlab.com/api/v4/user | grep -o '"username":"[^"]*"'
```

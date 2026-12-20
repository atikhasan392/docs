# Ubuntu 26.04 LTS on WSL2: Development Environment Setup

```txt
Windows 11 Pro
 └── WSL2 (Ubuntu 26.04 LTS, mirrored networking)
      ├── Apache 2 (web server)
      ├── PHP 8.5 + PHP-FPM
      ├── Composer
      ├── Laravel CLI
      ├── Node.js 26 (nvm) / npm / bun
      ├── MySQL 8.4 + phpMyAdmin
      ├── Redis
      ├── Git + SSH (GitHub & GitLab)
      └── Projects: Laravel / Astro
```

---

### 01. WSL2 Installation (Windows PowerShell)

```powershell
wsl --install --no-distribution
wsl --list --online
wsl --install -d Ubuntu-26.04

# ⚠️ WARNING: Permanently deletes the distribution and all its files
# wsl --unregister Ubuntu-26.04
```

---

### 02. Configure `.wslconfig` (Windows PowerShell)

```powershell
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

wsl --shutdown
```

---

### 03. System Packages

```bash
sudo apt update
sudo apt full-upgrade -y
sudo apt autoclean && sudo apt autoremove --purge -y

# Pre-answer phpMyAdmin prompts (prevents interactive popups)
echo "phpmyadmin phpmyadmin/reconfigure-webserver multiselect apache2" | sudo debconf-set-selections
echo "phpmyadmin phpmyadmin/dbconfig-install boolean false" | sudo debconf-set-selections

# Core packages
sudo apt install -y --no-install-recommends \
    apache2 sqlite3 mysql-server mysql-client redis-server redis-tools phpmyadmin \
    git gh glab curl wget gpg file tree zip unzip \
    ca-certificates bind9-dnsutils iproute2 rsync zstd \
    htop nano less openssh-server
```

---

### 04. PHP 8.5 + PHP-FPM

```bash
sudo apt install -y --no-install-recommends \
    php8.5 php8.5-{cli,fpm,common,bcmath,curl,gd,intl,mbstring,mysql,readline,redis,sqlite3,xml,zip}

# Local development settings (CLI and FPM)
sudo tee /etc/php/8.5/cli/conf.d/99-local-dev.ini /etc/php/8.5/fpm/conf.d/99-local-dev.ini >/dev/null <<'EOF'
memory_limit                    = 512M
max_execution_time              = 120
max_input_time                  = 120
max_input_vars                  = 10000
file_uploads                    = On
upload_max_filesize             = 1024M
post_max_size                   = 1100M
max_file_uploads                = 50
default_socket_timeout          = 60
date.timezone                   = Asia/Dhaka
short_open_tag                  = Off
display_errors                  = On
display_startup_errors          = On
log_errors                      = On
error_reporting                 = E_ALL
html_errors                     = On
realpath_cache_size             = 16M
realpath_cache_ttl              = 120
zend.assertions                 = 1
assert.exception                = 1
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

sudo systemctl enable --now php8.5-fpm
sudo systemctl restart php8.5-fpm
php -v
```

---

### 05. Composer, Node.js, bun, Laravel CLI

```bash
# Composer
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
sudo php composer-setup.php --install-dir=/usr/local/bin --filename=composer
rm composer-setup.php
composer --version

# Node.js 26 via nvm
curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.42.0/install.sh | bash
source "$HOME/.bashrc"
nvm install 26
nvm use 26
node -v
npm -v

# bun
curl -fsSL https://bun.sh/install | bash
source "$HOME/.bashrc"
bun --version

# Laravel CLI
curl -fsSL https://laravel.com/install.sh | sh
source "$HOME/.config/laravel-cli/env.sh"
laravel --version
```

---

### 06. MySQL 8.4, Redis, Apache, phpMyAdmin, OpenSSH

```bash
# MySQL 8.4
sudo systemctl enable --now mysql
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY ''; FLUSH PRIVILEGES;"
mysql -u root -e "SELECT VERSION(), @@hostname, USER();"

# Redis (PONG = working)
sudo systemctl enable --now redis-server
redis-cli ping

# Apache with PHP-FPM
sudo a2enmod rewrite headers proxy_fcgi setenvif
sudo a2dismod php8.5 2>/dev/null || true
sudo a2enconf php8.5-fpm
sudo systemctl enable --now apache2
sudo systemctl restart php8.5-fpm apache2

# phpMyAdmin
sudo tee /etc/phpmyadmin/conf.d/99-autologin.php >/dev/null <<'EOF'
<?php
$cfg['Servers'][1]['auth_type']       = 'config';
$cfg['Servers'][1]['user']            = 'root';
$cfg['Servers'][1]['password']        = '';
$cfg['Servers'][1]['AllowNoPassword'] = true;
EOF

sudo git clone --depth 1 https://github.com/atikhasan392/DarkOrange.git /usr/share/phpmyadmin/themes/DarkOrange 2>/dev/null || true

# OpenSSH Server
sudo tee /etc/ssh/sshd_config.d/99-wsl-ssh.conf >/dev/null <<'EOF'
Port 22
ListenAddress 0.0.0.0
PasswordAuthentication yes
PubkeyAuthentication yes
EOF

sudo sshd -t
sudo systemctl enable --now ssh
sudo systemctl restart ssh
ss -tlnp | grep 22
hostname -I
```

---

### 07. Git, SSH & GitHub/GitLab

```bash
GIT_EMAIL="<YOUR_EMAIL>"

git config --global user.name "ATik HaSan"
git config --global user.email "$GIT_EMAIL"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global rebase.autoStash true
git config --global push.autoSetupRemote true
git config --global fetch.prune true

# SSH key (skipped if it exists)
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
[ -f "$HOME/.ssh/id_ed25519" ] || ssh-keygen -t ed25519 -C "$GIT_EMAIL" -f "$HOME/.ssh/id_ed25519" -N ""

cat > "$HOME/.ssh/config" <<'EOF'
Host github.com gitlab.com
    User git
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
    ServerAliveInterval 60
EOF
chmod 600 "$HOME/.ssh/config"

# CLI login
gh auth login
glab auth login

# Add public key
gh ssh-key add "$HOME/.ssh/id_ed25519.pub" --title "TUF GAMING (WSL2)" 2>/dev/null || true
glab ssh-key add "$HOME/.ssh/id_ed25519.pub" --title "TUF GAMING (WSL2)" 2>/dev/null || true

# GitHub: https://github.com/settings/keys
# GitLab: https://gitlab.com/-/user_settings/ssh_keys

# Verify
ssh -T git@github.com
ssh -T git@gitlab.com
```

---

### 08. Windows Firewall Port Forward

```powershell
New-NetFirewallRule -Name "WSL2-HTTP" -DisplayName "WSL2 Apache HTTP" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 80
New-NetFirewallRule -Name "WSL2-SSH" -DisplayName "WSL2 SSH Server" -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22

# Verification
Get-NetFirewallRule -Name "WSL2-HTTP" | Select-Object Name, DisplayName, Enabled, Action
Get-NetFirewallRule -Name "WSL2-SSH" | Select-Object Name, DisplayName, Enabled, Action
```

---

### 09. Bash Customization

```bash
cat >> "$HOME/.bashrc" <<'EOF'

# Shell History
export HISTFILE=/dev/null
export HISTSIZE=5000
export HISTCONTROL=ignoreboth:erasedups
unset HISTIGNORE

# Aliases
alias cls='clear'
EOF

source "$HOME/.bashrc"
```

# UBUNTU 26.04 LTS ON WSL2: DEVELOPMENT ENVIRONMENT SETUP

### OVERVIEW

```text
Windows 11 Pro
 └── WSL2 (Ubuntu 26.04 LTS, mirrored networking)
      ├── PHP 8.5 (CLI + FPM)
      ├── Apache2
      ├── MySQL 8.4
      ├── phpMyAdmin
      ├── Redis 8.0.5
      └── Git + OpenSSH
```

### 01. INSTALL WSL2 & UBUNTU 26.04 LTS

```powershell
# 01. Install Ubuntu 26.04 LTS
wsl.exe --install
wsl.exe --list --online
wsl.exe --install -d Ubuntu-26.04
# ⚠️ WARNING: "wsl.exe --unregister Ubuntu-26.04" deletes OS and all its data.


# 02. Configure Global .wslconfig File
$cfg = "$env:UserProfile\.wslconfig"
$wslconfig = @"
[wsl2]
networkingMode=mirrored
guiApplications=false
dnsTunneling=true

[experimental]
bestEffortDnsParsing=true
hostAddressLoopback=true
sparseVhd=true

[general]
instanceIdleTimeout=-1
"@

Set-Content -Path $cfg -Value $wslconfig -Encoding UTF8


# 03. Restart WSL2 Engine
wsl.exe --shutdown
```

### 02. UPDATE THE SYSTEM AND INSTALL BASE PACKAGES

```bash
# 01. Update & Upgrade System Packages
sudo apt update
sudo apt full-upgrade -y


# 02. Install Essential CLI Tools & Web Server
sudo apt install -y --no-install-recommends \
    curl file tree zip unzip htop nano less apache2 jq git \
    ca-certificates lsb-release rsync bind9-dnsutils iproute2 \
    openssh-client


# 03. Install PHP 8.5 & Extensions
sudo apt install -y --no-install-recommends \
    php8.5 php8.5-cli php8.5-fpm php8.5-common php8.5-curl  \
    php8.5-bcmath php8.5-mysql php8.5-redis php8.5-mongodb php8.5-gd \
    php8.5-readline php8.5-intl php8.5-zip php8.5-xml php8.5-mbstring


# 04. Install database
sudo apt install -y --no-install-recommends \
    mysql-server mysql-client redis-server redis-tools


# 05. Clean Up Unused Packages
sudo apt autoclean
sudo apt autoremove --purge -y
```

### 03. INSTALL PHP 8.5 & REQUIRED EXTENSIONS

```bash
# 01. Create Custom Local Dev INI Configuration
sudo tee /etc/php/8.5/{cli,fpm}/conf.d/99-dev.ini >/dev/null <<'EOF'
; Resource limits
memory_limit                = 512M
max_execution_time          = 120
max_input_time              = 120
max_input_vars              = 10000

; File uploads
file_uploads                = On
upload_max_filesize         = 256M
post_max_size               = 260M

; General
date.timezone               = Asia/Dhaka

; Error reporting
display_errors              = On
log_errors                  = On
error_reporting             = E_ALL
html_errors                 = On

; OPcache
opcache.enable              = 1
opcache.enable_cli          = 0
opcache.memory_consumption  = 256
opcache.validate_timestamps = 1
opcache.revalidate_freq     = 0
EOF


# 02. Enable & Restart PHP-FPM
sudo systemctl enable --now php8.5-fpm
sudo systemctl restart php8.5-fpm


# 03. Connect Apache2 to PHP-FPM
sudo a2enmod proxy_fcgi setenvif
sudo a2enconf php8.5-fpm
sudo systemctl enable --now apache2
sudo apache2ctl configtest && sudo systemctl reload apache2
sudo systemctl restart php8.5-fpm
```

### 04. INSTALL & CONFIGURE MYSQL 8.4 & REDIS

```bash
# 01. Create Custom Local Dev Config
sudo tee /etc/mysql/mysql.conf.d/99-dev.cnf >/dev/null <<'EOF'
[mysqld]

# Character Set
character-set-server    = utf8mb4
collation-server        = utf8mb4_unicode_ci

# Timezone
default-time-zone       = '+06:00'

# Network & Connections
bind-address            = 127.0.0.1
mysqlx-bind-address     = 127.0.0.1

# Performance & Limits
max_allowed_packet      = 256M
innodb_buffer_pool_size = 512M

# Development
local_infile            = OFF
EOF


# 02. Enable, Start & Configure Root User (development only)
sudo systemctl enable --now mysql
sudo systemctl restart mysql
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY ''; FLUSH PRIVILEGES;"


# 03. Verify
mysql -u root -e "SELECT VERSION() AS mysql_version, @@character_set_server AS character_set, @@collation_server AS collation, @@time_zone AS timezone, @@local_infile AS local_infile;"
```

```bash
# 01. Enable & Restart Redis
sudo systemctl enable --now redis-server
sudo systemctl restart redis-server


# 02. Verify
redis-cli INFO server
redis-cli PING
redis-cli CONFIG GET maxmemory
```

### 05. INSTALL & CONFIGURE PHPMYADMIN

```bash
# 01. Install phpMyAdmin
sudo debconf-set-selections <<'EOF'
phpmyadmin phpmyadmin/reconfigure-webserver multiselect apache2
phpmyadmin phpmyadmin/dbconfig-install boolean true
phpmyadmin phpmyadmin/mysql/admin-user string root
phpmyadmin phpmyadmin/mysql/admin-pass password
phpmyadmin phpmyadmin/mysql/app-pass password
EOF

sudo apt install -y --no-install-recommends phpmyadmin


# 02. Configure Automatic Login
sudo tee /etc/phpmyadmin/conf.d/99-autologin.php >/dev/null <<'EOF'
<?php
$cfg['Servers'][1]['auth_type']       = 'config';
$cfg['Servers'][1]['user']            = 'root';
$cfg['Servers'][1]['password']        = '';
$cfg['Servers'][1]['AllowNoPassword'] = true;
EOF


# 03. Install DarkOrange Theme
[ -d /usr/share/phpmyadmin/themes/DarkOrange ] || sudo git clone --depth 1 https://github.com/atikhasan392/DarkOrange.git /usr/share/phpmyadmin/themes/DarkOrange


# 04. Configure Apache2 & PHP-FPM
sudo a2enmod proxy_fcgi setenvif
sudo a2enconf php8.5-fpm phpmyadmin


# 05. Validate & Restart Services
sudo apache2ctl configtest && sudo systemctl enable --now apache2
sudo systemctl restart apache2 php8.5-fpm
```

### 06. CONFIGURE GIT & OPENSSH

```bash
# 01. Set Global Git Identity
git config --global user.name "ATik HaSan"
git config --global user.email "nexus@atikhasan.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global rebase.autoStash true
git config --global push.autoSetupRemote true
git config --global fetch.prune true


# 02. Generate One SSH Key
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"

ssh-keygen -t ed25519 -C "github-gitlab" -f "$HOME/.ssh/id_ed25519"


# 03. Configure SSH
cat > "$HOME/.ssh/config" <<'EOF'
Host github.com gitlab.com
    User git
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
EOF

chmod 600 "$HOME/.ssh/config"
chmod 600 "$HOME/.ssh/id_ed25519"


# 04. View Public Key
cat "$HOME/.ssh/id_ed25519.pub"

# Manual fallback URLs if needed:
# cat $HOME/.ssh/id_ed25519.pub
# GitHub: https://github.com/settings/keys
# GitLab: https://gitlab.com/-/user_settings/ssh_keys


# 05. Connection Test
ssh -T git@github.com
ssh -T git@gitlab.com
```

### 07. CONFIGURE SHELL HISTORY & ALIASES

```bash
# 01. Append Shell Settings & Aliases
printf '\n' >> "$HOME/.bashrc"

cat >> "$HOME/.bashrc" <<'EOF'
# Shell History (disabled: commands are not saved to disk)
export HISTFILE=/dev/null
export HISTSIZE=5000
export HISTCONTROL=ignoreboth:erasedups

# Custom Terminal Aliases
alias cls='clear'
EOF

# 02. Reload Shell Configuration
source "$HOME/.bashrc"
```

# Nginx Proxy Server Setup Guide for Cal.com

This guide explains how to install and configure nginx as a reverse proxy for your Cal.com instance.

## Prerequisites

- macOS, Ubuntu/Debian, or CentOS/RHEL server
- Cal.com running on localhost:3000
- Root or sudo access (admin access on macOS)
- Domain name pointing to your server

## Step 1: Install Nginx

### macOS (using Homebrew):
```bash
# Install Homebrew if not already installed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install nginx
brew install nginx

# Start nginx
brew services start nginx

# To start nginx automatically at login
brew services start nginx --user
```

**Note:** For Apple Silicon Macs (M1/M2/M3), Homebrew installs to `/opt/homebrew/` instead of `/usr/local/`

### macOS (using MacPorts):
```bash
# Install nginx
sudo port install nginx

# Start nginx
sudo port load nginx

# Configure to start automatically
sudo launchctl load -w /opt/local/etc/LaunchDaemons/org.macports.nginx.plist
```

### Ubuntu/Debian:
```bash
# Update package list
sudo apt update

# Install nginx
sudo apt install nginx -y

# Start and enable nginx
sudo systemctl start nginx
sudo systemctl enable nginx
```

### CentOS/RHEL/Fedora:
```bash
# Install nginx
sudo dnf install nginx -y  # For Fedora/newer RHEL
# OR
sudo yum install nginx -y  # For older CentOS/RHEL

# Start and enable nginx
sudo systemctl start nginx
sudo systemctl enable nginx
```

### Verify Installation:
```bash
# Check nginx status
# macOS with Homebrew:
brew services list | grep nginx

# Linux systems:
sudo systemctl status nginx

# Test default page (all systems)
curl http://localhost
# or visit http://localhost in your browser
```

## Step 2: Configure Firewall

### macOS:
```bash
# macOS firewall is typically managed through System Preferences
# For command line configuration:

# Check if Application Firewall is enabled
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# Allow nginx through firewall (if needed)
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add /usr/local/bin/nginx
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --unblockapp /usr/local/bin/nginx

# Alternative: Use pfctl for advanced firewall rules (advanced users)
# Note: Most home/development setups on macOS don't require firewall changes
```

### Ubuntu (UFW):
```bash
# Allow nginx through firewall
sudo ufw allow 'Nginx Full'

# Or manually allow ports
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Check status
sudo ufw status
```

### CentOS/RHEL (firewalld):
```bash
# Allow HTTP and HTTPS
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https

# Reload firewall
sudo firewall-cmd --reload

# Check status
sudo firewall-cmd --list-all
```

## Step 3: Basic Nginx Configuration

### 3.1 Locate Nginx Configuration

#### macOS with Homebrew:
```bash
# Find nginx configuration directory
brew --prefix nginx
# Intel Macs: /usr/local/etc/nginx/
# Apple Silicon Macs: /opt/homebrew/etc/nginx/

# Configuration file location
ls -la $(brew --prefix)/etc/nginx/nginx.conf

# Create servers directory for site configs
sudo mkdir -p $(brew --prefix)/etc/nginx/servers
```

#### macOS with MacPorts:
```bash
# Configuration directory
ls -la /opt/local/etc/nginx/

# Create sites directory
sudo mkdir -p /opt/local/etc/nginx/sites-available
sudo mkdir -p /opt/local/etc/nginx/sites-enabled
```

#### Linux systems:
```bash
# Configuration directory
ls -la /etc/nginx/

# Sites directory (Ubuntu/Debian)
ls -la /etc/nginx/sites-available/
ls -la /etc/nginx/sites-enabled/
```

### 3.2 Remove Default Site

#### macOS:
```bash
# Homebrew - edit main config to remove default server block
sudo nano $(brew --prefix)/etc/nginx/nginx.conf

# Look for and comment out or remove the default server block:
# server {
#     listen       8080;
#     server_name  localhost;
#     ...
# }
```

#### Linux:
```bash
# Remove default nginx site
sudo rm -f /etc/nginx/sites-enabled/default
sudo rm -f /etc/nginx/sites-available/default

# For CentOS/RHEL, comment out default server block in nginx.conf
sudo nano /etc/nginx/nginx.conf
```

### 3.3 Create Directory Structure

**Note:** This step creates directories for static website files and logs. Skip this if you're only using nginx as a reverse proxy for Cal.com (no static files to serve).

#### For Local Development (macOS):
```bash
# Only needed if running nginx locally on your Mac for development/testing
# Create directories for your site files and logs
sudo mkdir -p $(brew --prefix)/var/www/your-domain.com
sudo mkdir -p $(brew --prefix)/var/log/nginx

# Set ownership so you can edit files without sudo
sudo chown -R $(whoami):staff $(brew --prefix)/var/www/your-domain.com
sudo chmod -R 755 $(brew --prefix)/var/www/your-domain.com
```

#### For Production Server (Linux):
```bash
# Create directories for static website files (if serving static content)
sudo mkdir -p /var/www/your-domain.com

# Log directory usually exists, but create if needed
sudo mkdir -p /var/log/nginx

# Set ownership for static files
sudo chown -R $USER:$USER /var/www/your-domain.com
sudo chmod -R 755 /var/www/your-domain.com
```

#### When do you need these directories?

**You NEED `/var/log/nginx/`:**
- Always (for nginx access and error logs)
- Critical for troubleshooting issues

**You NEED `/var/www/your-domain.com/` if:**
- Serving static website files (HTML, CSS, images)
- Using the main domain config for a static site
- NOT needed if only using nginx as a reverse proxy to Cal.com

**You DON'T NEED `/var/www/` if:**
- Only proxying to Cal.com (no static files)
- Using subdomain setup where nginx just forwards requests

## Step 4: Deploy Cal.com Nginx Configuration

### 4.1 Copy Configuration File

**Note:** The `servers/` and `sites-available/` directories serve the same purpose but are used by different nginx setups:

- **`servers/` (Homebrew)**: All `.conf` files are automatically active
- **`sites-available/` (Linux)**: Configurations stored here are inactive until enabled via symlinks to `sites-enabled/`

#### macOS with Homebrew:
```bash
# Copy the provided nginx-calcom.conf to servers directory
sudo cp nginx-calcom.conf $(brew --prefix)/etc/nginx/servers/your-domain.com.conf

# Ensure the main nginx.conf includes the servers directory
# Edit nginx.conf and add this line in the http block:
sudo nano $(brew --prefix)/etc/nginx/nginx.conf
# Add: include servers/*;
```

**Homebrew users:** Your config is immediately active once placed in `servers/`. No additional enabling step needed.

#### macOS with MacPorts:
```bash
# Copy to sites-available (inactive storage)
sudo cp nginx-calcom.conf /opt/local/etc/nginx/sites-available/your-domain.com

# Create symbolic link to enable (makes it active)
sudo ln -s /opt/local/etc/nginx/sites-available/your-domain.com /opt/local/etc/nginx/sites-enabled/

# Ensure nginx.conf includes sites-enabled
sudo nano /opt/local/etc/nginx/nginx.conf
# Add: include sites-enabled/*;
```

#### Linux (Ubuntu/Debian):
```bash
# Copy the provided nginx-calcom.conf to sites-available (inactive storage)
sudo cp nginx-calcom.conf /etc/nginx/sites-available/your-domain.com

# Note: This config is NOT active yet - you need to enable it in step 4.3
```

#### Linux (CentOS/RHEL):
```bash
# For CentOS/RHEL (no sites-available/sites-enabled structure)
# Copy directly to conf.d - automatically active
sudo cp nginx-calcom.conf /etc/nginx/conf.d/your-domain.com.conf
```

### 4.2 Customize Configuration

#### macOS:
```bash
# Homebrew
sudo nano $(brew --prefix)/etc/nginx/servers/your-domain.com.conf

# MacPorts
sudo nano /opt/local/etc/nginx/sites-available/your-domain.com
```

#### Linux:
```bash
# Ubuntu/Debian
sudo nano /etc/nginx/sites-available/your-domain.com

# CentOS/RHEL
sudo nano /etc/nginx/conf.d/your-domain.com.conf
```

**Required changes:**
1. Replace `your-domain.com` with your actual domain:
   ```nginx
   server_name cal.example.com www.cal.example.com;
   ```

2. Verify Cal.com port (default is 3000):
   ```nginx
   proxy_pass http://localhost:3000;
   ```

3. Update SSL certificate paths (after obtaining certificates):
   
   **macOS:**
   ```nginx
   ssl_certificate $(brew --prefix)/etc/ssl/certs/your-domain.com.pem;
   ssl_certificate_key $(brew --prefix)/etc/ssl/private/your-domain.com.key;
   ```
   
   **Linux:**
   ```nginx
   ssl_certificate /etc/ssl/certs/your-domain.com.pem;
   ssl_certificate_key /etc/ssl/private/your-domain.com.key;
   ```

4. Update log file paths for macOS:
   
   **macOS:**
   ```nginx
   access_log $(brew --prefix)/var/log/nginx/calcom_access.log;
   error_log $(brew --prefix)/var/log/nginx/calcom_error.log;
   ```

### 4.3 Enable Site

#### macOS with Homebrew:
```bash
# No additional step needed if using servers/ directory
# Check for configuration errors
sudo nginx -t
```

#### macOS with MacPorts:
```bash
# Create symbolic link to enable site
sudo ln -s /opt/local/etc/nginx/sites-available/your-domain.com /opt/local/etc/nginx/sites-enabled/

# Check for configuration errors
sudo nginx -t
```

#### Linux (Ubuntu/Debian):
```bash
# Create symbolic link to enable site
sudo ln -s /etc/nginx/sites-available/your-domain.com /etc/nginx/sites-enabled/

# Check for any configuration errors
sudo nginx -t
```

#### Linux (CentOS/RHEL):
```bash
# No additional step needed for conf.d
# Check for configuration errors
sudo nginx -t
```

## Step 5: SSL Certificate Setup

### Option A: Let's Encrypt (Free SSL)

#### Install Certbot:

**macOS:**
```bash
# Using Homebrew
brew install certbot

# Note: nginx plugin may not be available on macOS
# You'll likely need to use standalone mode
```

**Linux:**
```bash
# Ubuntu/Debian
sudo apt install certbot python3-certbot-nginx -y

# CentOS/RHEL/Fedora
sudo dnf install certbot python3-certbot-nginx -y
```

#### Temporary HTTP-only Configuration:
First, create a temporary HTTP-only version of your config:

**macOS:**
```bash
# Homebrew
sudo nano $(brew --prefix)/etc/nginx/servers/your-domain.com-temp.conf

# MacPorts
sudo nano /opt/local/etc/nginx/sites-available/your-domain.com-temp
```

**Linux:**
```bash
# Ubuntu/Debian
sudo nano /etc/nginx/sites-available/your-domain.com-temp

# CentOS/RHEL
sudo nano /etc/nginx/conf.d/your-domain.com-temp.conf
```

Add this minimal configuration:
```nginx
server {
    listen 80;
    server_name your-domain.com www.your-domain.com;
    
    location / {
        proxy_pass http://localhost:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

#### Enable temporary config and get certificate:

**macOS:**
```bash
# Stop nginx first
brew services stop nginx
# or for MacPorts: sudo port unload nginx

# For standalone mode (recommended for macOS)
sudo certbot certonly --standalone -d your-domain.com -d www.your-domain.com

# Start nginx again
brew services start nginx
# or for MacPorts: sudo port load nginx
```

**Linux:**
```bash
# Enable temporary config (Ubuntu/Debian)
sudo ln -sf /etc/nginx/sites-available/your-domain.com-temp /etc/nginx/sites-enabled/your-domain.com

# Test and reload
sudo nginx -t && sudo systemctl reload nginx

# Get SSL certificate
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# Switch back to full config
sudo ln -sf /etc/nginx/sites-available/your-domain.com /etc/nginx/sites-enabled/your-domain.com
```

#### Update SSL certificate paths:

**macOS:**
```bash
# Create SSL directories
sudo mkdir -p $(brew --prefix)/etc/ssl/certs $(brew --prefix)/etc/ssl/private

# Copy Let's Encrypt certificates (if using certbot on macOS)
sudo cp /etc/letsencrypt/live/your-domain.com/fullchain.pem $(brew --prefix)/etc/ssl/certs/your-domain.com.pem
sudo cp /etc/letsencrypt/live/your-domain.com/privkey.pem $(brew --prefix)/etc/ssl/private/your-domain.com.key

# Update config file
sudo nano $(brew --prefix)/etc/nginx/servers/your-domain.com.conf
```

**Linux:**
```bash
# Update SSL paths in your config to use Let's Encrypt certificates
sudo nano /etc/nginx/sites-available/your-domain.com
```

Update SSL certificate paths to:
```nginx
ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
```

### Option B: Cloudflare Origin Certificate (Recommended for Cloudflare users)

If using Cloudflare, this is the easiest option and works seamlessly with Cloudflare's proxy service.

#### Generate Cloudflare Origin Certificate:

1. **Go to Cloudflare Dashboard** → Your domain → **SSL/TLS** → **Origin Server**
2. **Click "Create Certificate"**
3. **Configure certificate:**
   - Choose: "Let Cloudflare generate a private key and a CSR"
   - Hostnames: `caldotcom.yourdomain.com`, `*.yourdomain.com` (or your specific domain)
   - Key type: RSA (2048)
   - Certificate validity: 15 years
4. **Click "Create"**

#### Install Certificate on Server:

**Linux:**
```bash
# Create SSL directories
sudo mkdir -p /etc/ssl/certs /etc/ssl/private

# Save origin certificate (copy content from Cloudflare dashboard)
sudo nano /etc/ssl/certs/caldotcom.yourdomain.com.pem
# Paste the "Origin Certificate" content here

# Save private key (copy content from Cloudflare dashboard)
sudo nano /etc/ssl/private/caldotcom.yourdomain.com.key
# Paste the "Private Key" content here

# Set proper permissions
sudo chmod 644 /etc/ssl/certs/caldotcom.yourdomain.com.pem
sudo chmod 600 /etc/ssl/private/caldotcom.yourdomain.com.key
```

**macOS:**
```bash
# Create SSL directories
sudo mkdir -p $(brew --prefix)/etc/ssl/certs $(brew --prefix)/etc/ssl/private

# Save origin certificate
sudo nano $(brew --prefix)/etc/ssl/certs/caldotcom.yourdomain.com.pem
# Paste the "Origin Certificate" content here

# Save private key
sudo nano $(brew --prefix)/etc/ssl/private/caldotcom.yourdomain.com.key
# Paste the "Private Key" content here

# Set proper permissions
sudo chmod 644 $(brew --prefix)/etc/ssl/certs/caldotcom.yourdomain.com.pem
sudo chmod 600 $(brew --prefix)/etc/ssl/private/caldotcom.yourdomain.com.key
```

#### Update Nginx Configuration:

Make sure your nginx config uses the correct certificate paths:

**Linux:**
```nginx
ssl_certificate /etc/ssl/certs/caldotcom.yourdomain.com.pem;
ssl_certificate_key /etc/ssl/private/caldotcom.yourdomain.com.key;
```

**macOS:**
```nginx
ssl_certificate $(brew --prefix)/etc/ssl/certs/caldotcom.yourdomain.com.pem;
ssl_certificate_key $(brew --prefix)/etc/ssl/private/caldotcom.yourdomain.com.key;
```

#### Set Cloudflare SSL Mode:

1. **Go to SSL/TLS** → **Overview**
2. **Set encryption mode to "Full (strict)"**
3. **Enable "Always Use HTTPS"** in **SSL/TLS** → **Edge Certificates**

**Note:** For complete Cloudflare setup including DNS configuration, see the separate `cloudflare-setup-guide.md` file.

## Step 6: Verify and Start Nginx

### 6.1 Test Configuration

**All systems:**
```bash
# Test nginx configuration
sudo nginx -t
```

**macOS:**
```bash
# If test passes, reload nginx
brew services restart nginx
# or for MacPorts: sudo port reload nginx

# Alternative manual reload
sudo nginx -s reload
```

**Linux:**
```bash
# If test passes, reload nginx
sudo systemctl reload nginx
```

### 6.2 Check Cal.com is Running
```bash
# Verify Cal.com is running on port 3000
sudo netstat -tlnp | grep :3000
# OR
sudo ss -tlnp | grep :3000

# Check if Cal.com responds
curl http://localhost:3000
```

### 6.3 Test Proxy Setup
```bash
# Test HTTP (should redirect to HTTPS if SSL is configured)
curl -I http://your-domain.com

# Test HTTPS
curl -I https://your-domain.com
```

**Check nginx access logs:**

**macOS:**
```bash
# Check nginx access logs
sudo tail -f $(brew --prefix)/var/log/nginx/calcom_access.log
```

**Linux:**
```bash
# Check nginx access logs
sudo tail -f /var/log/nginx/calcom_access.log
```

## Step 7: Performance Optimization

### 7.1 Increase Worker Connections
Edit nginx main configuration:

**macOS:**
```bash
# Homebrew
sudo nano $(brew --prefix)/etc/nginx/nginx.conf

# MacPorts
sudo nano /opt/local/etc/nginx/nginx.conf
```

**Linux:**
```bash
sudo nano /etc/nginx/nginx.conf
```

Optimize these settings:
```nginx
worker_processes auto;
worker_connections 1024;

http {
    # Enable sendfile
    sendfile on;
    
    # Optimize TCP
    tcp_nopush on;
    tcp_nodelay on;
    
    # Set timeouts
    keepalive_timeout 65;
    types_hash_max_size 2048;
    
    # Increase buffer sizes
    client_max_body_size 10M;
    client_body_buffer_size 16K;
    client_header_buffer_size 1k;
    large_client_header_buffers 2 1k;
}
```

### 7.2 Enable Gzip Compression
Ensure these settings are in your server block or http block:
```nginx
# Gzip compression
gzip on;
gzip_vary on;
gzip_min_length 1024;
gzip_proxied expired no-cache no-store private must-revalidate auth;
gzip_types
    text/plain
    text/css
    text/xml
    text/javascript
    application/x-javascript
    application/xml+rss
    application/javascript
    application/json;
```

## Step 8: Security Hardening

### 8.1 Hide Nginx Version
Add to nginx.conf in http block:
```nginx
server_tokens off;
```

### 8.2 Add Security Headers
These are already included in the provided configuration:
```nginx
add_header Strict-Transport-Security "max-age=63072000" always;
add_header X-Frame-Options DENY;
add_header X-Content-Type-Options nosniff;
add_header Referrer-Policy strict-origin-when-cross-origin;
```

### 8.3 Limit Request Rate (Optional)
Add to nginx.conf in http block:
```nginx
# Rate limiting
limit_req_zone $binary_remote_addr zone=login:10m rate=10r/m;
limit_req_zone $binary_remote_addr zone=api:10m rate=30r/m;
```

Then in your server block:
```nginx
location /api/auth/ {
    limit_req zone=login burst=5 nodelay;
    proxy_pass http://localhost:3000;
    # ... other proxy settings
}
```

## Step 9: Monitoring and Maintenance

### 9.1 Log Rotation
Nginx logs are usually handled by logrotate automatically. Verify:
```bash
sudo cat /etc/logrotate.d/nginx
```

### 9.2 Monitor Logs
```bash
# Monitor access logs
sudo tail -f /var/log/nginx/calcom_access.log

# Monitor error logs
sudo tail -f /var/log/nginx/calcom_error.log

# Monitor nginx error log
sudo tail -f /var/log/nginx/error.log
```

### 9.3 Automatic SSL Renewal (Let's Encrypt)
```bash
# Test renewal
sudo certbot renew --dry-run

# Check crontab for automatic renewal
sudo crontab -l
```

## Troubleshooting

### Common Issues:

1. **502 Bad Gateway**
   ```bash
   # Check if Cal.com is running
   sudo systemctl status your-calcom-service
   curl http://localhost:3000
   
   # Check nginx error logs
   sudo tail -f /var/log/nginx/error.log
   ```

2. **403 Forbidden**
   ```bash
   # Check file permissions
   sudo chmod -R 755 /var/www/your-domain.com
   
   # Check nginx user
   ps aux | grep nginx
   ```

3. **SSL Certificate Errors**
   ```bash
   # Check certificate validity
   sudo openssl x509 -in /etc/ssl/certs/your-domain.com.pem -text -noout
   
   # Verify certificate paths in nginx config
   sudo nginx -t
   ```

### Useful Commands:

**macOS:**
```bash
# Restart nginx
brew services restart nginx
# or: sudo port reload nginx (MacPorts)

# Reload nginx (without dropping connections)
sudo nginx -s reload

# Check nginx status
brew services list | grep nginx
# or: sudo port installed nginx (MacPorts)

# Test configuration
sudo nginx -t

# Check listening ports
sudo lsof -i :80
sudo lsof -i :443

# Stop nginx
brew services stop nginx
# or: sudo port unload nginx (MacPorts)

# Start nginx
brew services start nginx
# or: sudo port load nginx (MacPorts)
```

**Linux:**
```bash
# Restart nginx
sudo systemctl restart nginx

# Reload nginx (without dropping connections)
sudo systemctl reload nginx

# Check nginx status
sudo systemctl status nginx

# Test configuration
sudo nginx -t

# Check listening ports
sudo netstat -tlnp | grep nginx
```

## Directory Structure

After setup, your nginx structure should look like:

### macOS with Homebrew:

**Intel Macs:**
```
/usr/local/etc/nginx/
├── nginx.conf                          # Main nginx configuration
├── servers/
│   └── your-domain.com.conf            # Your Cal.com site config
└── ssl/
    ├── certs/
    │   └── your-domain.com.pem         # SSL certificate
    └── private/
        └── your-domain.com.key         # SSL private key

/usr/local/var/log/nginx/
├── access.log                          # Main access log
├── error.log                           # Main error log
├── calcom_access.log                   # Cal.com access log
└── calcom_error.log                    # Cal.com error log
```

**Apple Silicon Macs (M1/M2/M3):**
```
/opt/homebrew/etc/nginx/
├── nginx.conf                          # Main nginx configuration
├── servers/
│   └── your-domain.com.conf            # Your Cal.com site config
└── ssl/
    ├── certs/
    │   └── your-domain.com.pem         # SSL certificate
    └── private/
        └── your-domain.com.key         # SSL private key

/opt/homebrew/var/log/nginx/
├── access.log                          # Main access log
├── error.log                           # Main error log
├── calcom_access.log                   # Cal.com access log
└── calcom_error.log                    # Cal.com error log
```

### macOS with MacPorts:
```
/opt/local/etc/nginx/
├── nginx.conf                          # Main nginx configuration
├── sites-available/
│   └── your-domain.com                 # Your Cal.com site config
├── sites-enabled/
│   └── your-domain.com -> ../sites-available/your-domain.com
└── ssl/
    ├── certs/
    │   └── your-domain.com.pem         # SSL certificate
    └── private/
        └── your-domain.com.key         # SSL private key
```

### Linux:
```
/etc/nginx/
├── nginx.conf                          # Main nginx configuration
├── sites-available/
│   └── your-domain.com                  # Your Cal.com site config
├── sites-enabled/
│   └── your-domain.com -> ../sites-available/your-domain.com
├── conf.d/                             # Additional configs (CentOS/RHEL)
└── ssl/
    ├── certs/
    │   └── your-domain.com.pem         # SSL certificate
    └── private/
        └── your-domain.com.key         # SSL private key

/var/log/nginx/
├── access.log                          # Main access log
├── error.log                           # Main error log
├── calcom_access.log                   # Cal.com access log
└── calcom_error.log                    # Cal.com error log
```

Your Cal.com should now be accessible via `https://your-domain.com` with nginx as a reverse proxy!
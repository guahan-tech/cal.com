#!/bin/bash

# SSL Setup Script for Cal.com
# This script helps set up SSL certificates using Let's Encrypt

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   print_error "This script must be run as root"
   exit 1
fi

# Get domain name
read -p "Enter your domain name (e.g., cal.yourdomain.com): " DOMAIN
read -p "Enter your email for Let's Encrypt notifications: " EMAIL

if [[ -z "$DOMAIN" ]] || [[ -z "$EMAIL" ]]; then
    print_error "Domain and email are required"
    exit 1
fi

print_status "Setting up SSL certificates for domain: $DOMAIN"

# Install certbot if not already installed
if ! command -v certbot &> /dev/null; then
    print_status "Installing certbot..."
    
    # Detect OS
    if [[ -f /etc/debian_version ]]; then
        # Debian/Ubuntu
        apt-get update
        apt-get install -y certbot
        
        # Install appropriate plugin based on web server
        if command -v nginx &> /dev/null; then
            apt-get install -y python3-certbot-nginx
        fi
        
        if command -v apache2 &> /dev/null || command -v httpd &> /dev/null; then
            apt-get install -y python3-certbot-apache
        fi
        
    elif [[ -f /etc/redhat-release ]]; then
        # RHEL/CentOS/Fedora
        if command -v dnf &> /dev/null; then
            dnf install -y certbot
        else
            yum install -y certbot
        fi
        
        # Install appropriate plugin
        if command -v nginx &> /dev/null; then
            if command -v dnf &> /dev/null; then
                dnf install -y python3-certbot-nginx
            else
                yum install -y python3-certbot-nginx
            fi
        fi
        
        if command -v httpd &> /dev/null; then
            if command -v dnf &> /dev/null; then
                dnf install -y python3-certbot-apache
            else
                yum install -y python3-certbot-apache
            fi
        fi
    fi
fi

# Option 1: Automatic configuration (recommended)
print_status "Choose SSL setup method:"
echo "1. Automatic (certbot will configure your web server)"
echo "2. Manual (you'll configure the certificates manually)"
read -p "Enter your choice (1 or 2): " CHOICE

case $CHOICE in
    1)
        if command -v nginx &> /dev/null; then
            print_status "Configuring SSL with Nginx..."
            certbot --nginx -d "$DOMAIN" --email "$EMAIL" --agree-tos --non-interactive
        elif command -v apache2 &> /dev/null || command -v httpd &> /dev/null; then
            print_status "Configuring SSL with Apache..."
            certbot --apache -d "$DOMAIN" --email "$EMAIL" --agree-tos --non-interactive
        else
            print_error "No supported web server found (nginx or apache)"
            exit 1
        fi
        ;;
    2)
        print_status "Obtaining SSL certificates manually..."
        certbot certonly --standalone -d "$DOMAIN" --email "$EMAIL" --agree-tos --non-interactive
        
        print_status "Certificates obtained! Manual configuration required:"
        echo "Certificate: /etc/letsencrypt/live/$DOMAIN/fullchain.pem"
        echo "Private Key: /etc/letsencrypt/live/$DOMAIN/privkey.pem"
        echo ""
        print_warning "Update your web server configuration to use these certificates"
        ;;
    *)
        print_error "Invalid choice"
        exit 1
        ;;
esac

# Set up auto-renewal
print_status "Setting up automatic certificate renewal..."
(crontab -l 2>/dev/null; echo "0 12 * * * /usr/bin/certbot renew --quiet") | crontab -

# Test renewal
print_status "Testing certificate renewal..."
certbot renew --dry-run

print_status "SSL setup complete!"
print_status "Your Cal.com instance should now be accessible via HTTPS at: https://$DOMAIN"

# Additional security recommendations
print_warning "Security recommendations:"
echo "1. Configure firewall to only allow ports 22 (SSH), 80 (HTTP), and 443 (HTTPS)"
echo "2. Keep your system and Cal.com updated regularly"
echo "3. Monitor your logs for any suspicious activity"
echo "4. Consider setting up fail2ban for additional protection"
# Cloudflare Setup Guide for Cal.com

This guide explains how to configure Cloudflare with your Cal.com nginx setup.

## Prerequisites

- Domain registered and using Cloudflare nameservers
- Cal.com running on localhost:3000
- Nginx server with configurations provided

## Step 1: Cloudflare DNS Configuration

### 1.1 Add DNS Records in Cloudflare Dashboard

1. Log into your Cloudflare dashboard
2. Select your domain
3. Go to **DNS** → **Records**
4. Add the following records:

```
Type: A
Name: @ (root domain)
Content: YOUR_SERVER_IP
Proxy Status: Proxied (Orange Cloud)
TTL: Auto

Type: A
Name: www
Content: YOUR_SERVER_IP
Proxy Status: Proxied (Orange Cloud)
TTL: Auto

Type: A
Name: caldotcom (for your subdomain)
Content: YOUR_SERVER_IP
Proxy Status: Proxied (Orange Cloud)
TTL: Auto
```

## Step 2: SSL/TLS Configuration

### 2.1 Set SSL/TLS Mode
1. Go to **SSL/TLS** → **Overview**
2. Set encryption mode to **"Full (strict)"**

### 2.2 Generate Origin Certificate
1. Go to **SSL/TLS** → **Origin Server**
2. Click **"Create Certificate"**
3. Choose **"Let Cloudflare generate a private key and a CSR"**
4. Set hostnames to:
   - `caldotcom.yourdomain.com`
   - `*.yourdomain.com` (covers all subdomains including caldotcom)
5. Choose **"RSA (2048)"** key type
6. Set certificate validity to **15 years**
7. Click **"Create"**

### 2.3 Save Certificate Files
Save the generated certificate and private key to your server:

```bash
# Create SSL directory
sudo mkdir -p /etc/ssl/certs /etc/ssl/private

# Save origin certificate (copy from Cloudflare dashboard)
sudo nano /etc/ssl/certs/caldotcom.yourdomain.com.pem

# Save private key (copy from Cloudflare dashboard)
sudo nano /etc/ssl/private/caldotcom.yourdomain.com.key

# Set proper permissions
sudo chmod 644 /etc/ssl/certs/caldotcom.yourdomain.com.pem
sudo chmod 600 /etc/ssl/private/caldotcom.yourdomain.com.key
```

## Step 3: Cloudflare Security Settings

### 3.1 Security Level
- Go to **Security** → **Settings**
- Set **Security Level** to **"Medium"** or **"High"**

### 3.2 Bot Fight Mode
- Enable **"Bot Fight Mode"** in **Security** → **Bots**

### 3.3 Always Use HTTPS
- Go to **SSL/TLS** → **Edge Certificates**
- Enable **"Always Use HTTPS"**

## Step 4: Deploy Nginx Configuration

### 4.1 Copy Configuration Files
Transfer the nginx configuration files to your server:

```bash
# Copy the updated nginx-calcom.conf to your server
sudo cp nginx-calcom.conf /etc/nginx/sites-available/your-domain.com

# Create symbolic link
sudo ln -s /etc/nginx/sites-available/your-domain.com /etc/nginx/sites-enabled/

# Remove default site if exists
sudo rm -f /etc/nginx/sites-enabled/default
```

### 4.2 Update Configuration
Edit the configuration file and replace placeholders:

```bash
sudo nano /etc/nginx/sites-available/your-domain.com
```

Replace:
- `your-domain.com` with your actual domain
- Verify SSL certificate paths match step 2.3

### 4.3 Test and Restart Nginx
```bash
# Test nginx configuration
sudo nginx -t

# If test passes, restart nginx
sudo systemctl restart nginx

# Enable nginx to start on boot
sudo systemctl enable nginx
```

## Step 5: Verify Setup

### 5.1 Check SSL Grade
- Visit [SSL Labs](https://www.ssllabs.com/ssltest/)
- Test your domain for SSL configuration

### 5.2 Test Cloudflare Features
```bash
# Check if Cloudflare is active
curl -I https://your-domain.com | grep -i cf-

# Test real IP restoration
tail -f /var/log/nginx/calcom_access.log
```

### 5.3 Verify Cal.com Access
- Visit `https://your-domain.com`
- Ensure Cal.com loads properly
- Test booking functionality

## Step 6: Performance Optimization

### 6.1 Page Rules (Optional)
Create page rules in Cloudflare:
1. Go to **Rules** → **Page Rules**
2. Add rule for `your-domain.com/*`:
   - Browser Cache TTL: 4 hours
   - Cache Level: Standard

### 6.2 Speed Settings
- Go to **Speed** → **Optimization**
- Enable **"Auto Minify"** for CSS, JavaScript, HTML
- Enable **"Brotli"** compression

### 6.3 Caching Rules
- Go to **Caching** → **Configuration**
- Set **Browser Cache TTL** to **"4 hours"**
- Set **Cloudflare Cache TTL** to **"Standard"**

## Troubleshooting

### Common Issues:

1. **522 Connection Timed Out**
   - Check if Cal.com is running: `sudo systemctl status your-calcom-service`
   - Verify nginx is proxying to correct port (3000)

2. **525 SSL Handshake Failed**
   - Ensure origin certificate is properly installed
   - Verify SSL/TLS mode is set to "Full (strict)"

3. **Origin Server Error**
   - Check nginx error logs: `sudo tail -f /var/log/nginx/calcom_error.log`
   - Verify nginx configuration: `sudo nginx -t`

4. **Real IP Issues**
   - Ensure Cloudflare IP ranges are up to date in nginx config
   - Check if `real_ip_header CF-Connecting-IP;` is set

### Verification Commands:
```bash
# Check nginx status
sudo systemctl status nginx

# Check certificate details
openssl x509 -in /etc/ssl/certs/your-domain.com.pem -text -noout

# Test from different locations
curl -H "Host: your-domain.com" http://YOUR_SERVER_IP
curl -H "Host: your-domain.com" https://YOUR_SERVER_IP

# Check Cloudflare headers
curl -I https://your-domain.com
```

## Security Recommendations

1. **Firewall Configuration**:
   ```bash
   # Allow only necessary ports
   sudo ufw allow 22/tcp  # SSH
   sudo ufw allow 80/tcp  # HTTP
   sudo ufw allow 443/tcp # HTTPS
   sudo ufw enable
   ```

2. **Regular Updates**:
   - Keep nginx updated
   - Update Cloudflare IP ranges monthly
   - Monitor Cloudflare security advisories

3. **Monitoring**:
   - Set up log monitoring for unusual patterns
   - Monitor Cloudflare analytics for traffic patterns
   - Set up uptime monitoring

## Additional Cloudflare Features

### WAF Rules (Pro Plan+)
- Set up custom WAF rules to block malicious traffic
- Configure rate limiting rules

### Analytics
- Monitor traffic patterns in Cloudflare Analytics
- Set up alerts for unusual activity

### Load Balancing (Enterprise)
- Configure multiple origin servers for high availability
- Set up health checks

This completes your Cloudflare + nginx setup for Cal.com!
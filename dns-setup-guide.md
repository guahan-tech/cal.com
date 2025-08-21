# DNS Configuration Guide for Subdomain Setup

This guide explains how to configure DNS for a main domain with static content and a subdomain for Cal.com.

## Architecture Overview

- **Main Domain**: `yourdomain.com` → Static website
- **Cal.com Subdomain**: `cal.yourdomain.com` → Cal.com application
- **Optional Console**: `console.yourdomain.com` → Cal.com console (if using)

## DNS Records Configuration

### Required DNS Records

#### 1. Main Domain Records
```
# A record for main domain
yourdomain.com.         IN  A       YOUR_SERVER_IP

# A record for www subdomain (optional)
www.yourdomain.com.     IN  A       YOUR_SERVER_IP

# Or CNAME for www (alternative to A record)
www.yourdomain.com.     IN  CNAME   yourdomain.com.
```

#### 2. Cal.com Subdomain Records
```
# A record for Cal.com subdomain
cal.yourdomain.com.     IN  A       YOUR_SERVER_IP

# Or CNAME if using same server
cal.yourdomain.com.     IN  CNAME   yourdomain.com.
```

#### 3. Optional Console Subdomain
```
# A record for console subdomain (if using Cal.com console)
console.yourdomain.com. IN  A       YOUR_SERVER_IP
```

### Complete DNS Zone File Example

```bash
; DNS Zone file for yourdomain.com
$TTL 300
@       IN  SOA ns1.yourprovider.com. admin.yourdomain.com. (
            2024010101  ; Serial
            3600        ; Refresh
            1800        ; Retry
            604800      ; Expire
            300         ; Minimum TTL
)

; Name servers
@       IN  NS      ns1.yourprovider.com.
@       IN  NS      ns2.yourprovider.com.

; Main domain
@       IN  A       YOUR_SERVER_IP
www     IN  A       YOUR_SERVER_IP

; Cal.com subdomain
cal     IN  A       YOUR_SERVER_IP

; Optional console subdomain
console IN  A       YOUR_SERVER_IP

; Optional email records (if using email)
@       IN  MX  10  mail.yourdomain.com.
mail    IN  A       YOUR_MAIL_SERVER_IP
```

## Popular DNS Provider Configurations

### Cloudflare

1. **Add A Records**:
   ```
   Type: A, Name: @, Content: YOUR_SERVER_IP, Proxy: Orange Cloud (Proxied)
   Type: A, Name: www, Content: YOUR_SERVER_IP, Proxy: Orange Cloud (Proxied)
   Type: A, Name: cal, Content: YOUR_SERVER_IP, Proxy: Orange Cloud (Proxied)
   ```

2. **SSL/TLS Settings**:
   - Set SSL/TLS encryption mode to "Full (strict)"
   - Enable "Always Use HTTPS"

### Namecheap

1. **Advanced DNS Settings**:
   ```
   Type: A Record, Host: @, Value: YOUR_SERVER_IP, TTL: 300
   Type: A Record, Host: www, Value: YOUR_SERVER_IP, TTL: 300  
   Type: A Record, Host: cal, Value: YOUR_SERVER_IP, TTL: 300
   ```

### GoDaddy

1. **DNS Management**:
   ```
   Type: A, Name: @, Value: YOUR_SERVER_IP, TTL: 600
   Type: A, Name: www, Value: YOUR_SERVER_IP, TTL: 600
   Type: A, Name: cal, Value: YOUR_SERVER_IP, TTL: 600
   ```

### Route 53 (AWS)

1. **Create Hosted Zone**: `yourdomain.com`

2. **Add Records**:
   ```json
   {
     "Type": "A",
     "Name": "yourdomain.com",
     "Value": "YOUR_SERVER_IP",
     "TTL": 300
   }
   {
     "Type": "A", 
     "Name": "cal.yourdomain.com",
     "Value": "YOUR_SERVER_IP",
     "TTL": 300
   }
   ```

## SSL Certificate Requirements

### Option 1: Wildcard Certificate (Recommended)
- Single certificate for `*.yourdomain.com`
- Covers all subdomains
- Easier to manage

### Option 2: Individual Certificates
- Separate certificates for each domain/subdomain
- `yourdomain.com` and `www.yourdomain.com`
- `cal.yourdomain.com`

### Let's Encrypt Commands

#### Wildcard Certificate:
```bash
sudo certbot certonly --manual --preferred-challenges=dns \
  -d yourdomain.com -d *.yourdomain.com
```

#### Individual Certificates:
```bash
# Main domain
sudo certbot certonly --nginx -d yourdomain.com -d www.yourdomain.com

# Cal.com subdomain  
sudo certbot certonly --nginx -d cal.yourdomain.com
```

## DNS Propagation Check

After setting up DNS records, verify propagation:

```bash
# Check A records
dig yourdomain.com A
dig cal.yourdomain.com A

# Check from different locations
nslookup yourdomain.com 8.8.8.8
nslookup cal.yourdomain.com 8.8.8.8
```

Online tools:
- https://dnschecker.org/
- https://www.whatsmydns.net/

## Testing the Setup

1. **Main Domain**: Visit `https://yourdomain.com` - should show your static site
2. **Cal.com Subdomain**: Visit `https://cal.yourdomain.com` - should show Cal.com
3. **Cross-domain Integration**: Test embedding Cal.com widgets on main domain

## Troubleshooting

### Common Issues:

1. **DNS Not Propagating**:
   - Wait 24-48 hours for full propagation
   - Clear local DNS cache: `sudo systemctl flush-dns`

2. **SSL Certificate Errors**:
   - Ensure certificates cover all domains/subdomains
   - Check certificate expiration dates

3. **CORS Issues**:
   - Verify CORS headers in nginx configuration
   - Check browser developer tools for errors

4. **Cal.com Not Loading on Subdomain**:
   - Verify Cal.com is running on port 3001
   - Check nginx proxy configuration
   - Review nginx error logs

### Verification Commands:
```bash
# Test HTTP response
curl -I http://yourdomain.com
curl -I http://cal.yourdomain.com

# Test HTTPS
curl -I https://yourdomain.com  
curl -I https://cal.yourdomain.com

# Check SSL certificate
openssl s_client -connect yourdomain.com:443 -servername yourdomain.com
openssl s_client -connect cal.yourdomain.com:443 -servername cal.yourdomain.com
```
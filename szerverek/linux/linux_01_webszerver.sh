#!/bin/bash
set -euo pipefail

cat > /etc/netplan/50-boxflow.yaml <<'NET'
network:
  version: 2
  ethernets:
    ens33:
      addresses: [10.1.100.20/24, "2001:db8:b0f:1100::20/64"]
      routes: [{to: default, via: 10.1.100.1}]
      nameservers: {addresses: [10.1.100.10], search: [boxflow.local]}
NET
chmod 600 /etc/netplan/50-boxflow.yaml
netplan apply
hostnamectl set-hostname bp-linsrv

apt update
apt install -y nginx mariadb-server php-fpm php-mysql ufw rsync cifs-utils

SCRIPTDIR="$(cd "$(dirname "$0")" && pwd)"
WEBSRC="$SCRIPTDIR/boxflow"          # a weboldal mappája a szkript mellett
mysql < "$WEBSRC/sql/boxflow.sql"

mkdir -p /etc/ssl/boxflow
openssl req -x509 -nodes -days 825 -newkey rsa:2048 \
  -keyout /etc/ssl/boxflow/boxflow.key -out /etc/ssl/boxflow/boxflow.crt \
  -subj "/C=HU/O=BoxFlow Kft./CN=www.boxflow.hu" \
  -addext "subjectAltName=DNS:www.boxflow.hu,DNS:csomag.boxflow.local,IP:10.1.100.20"

mkdir -p /var/www/boxflow
rsync -a --delete --exclude sql "$WEBSRC/" /var/www/boxflow/
chown -R root:www-data /var/www/boxflow
find /var/www/boxflow -type d -exec chmod 750 {} +
find /var/www/boxflow -type f -exec chmod 640 {} +

PHPSOCK=$(ls /run/php/php*-fpm.sock | head -1)
cat > /etc/nginx/sites-available/boxflow <<NGINX
geo \$belso { default 0; 10.0.0.0/8 1; }

server {
    listen 80; listen [::]:80;
    server_name www.boxflow.hu csomag.boxflow.local;
    root /var/www/boxflow; index index.php;
    if (\$belso = 0) { return 301 https://\$host\$request_uri; }
    include snippets/boxflow-common.conf;
}
server {
    listen 443 ssl; listen [::]:443 ssl;
    server_name www.boxflow.hu csomag.boxflow.local;
    ssl_certificate     /etc/ssl/boxflow/boxflow.crt;

    ssl_certificate_key /etc/ssl/boxflow/boxflow.key;
    ssl_protocols TLSv1.2 TLSv1.3;
    root /var/www/boxflow; index index.php;
    include snippets/boxflow-common.conf;
}
NGINX
cat > /etc/nginx/snippets/boxflow-common.conf <<NGINX
server_tokens off;
add_header X-Content-Type-Options nosniff;
add_header X-Frame-Options SAMEORIGIN;
add_header Referrer-Policy same-origin;
location ^~ /inc/ { deny all; }
location ~ /\. { deny all; }
location /assets/ { expires 7d; }
location ~ \.php\$ { include snippets/fastcgi-php.conf; fastcgi_pass unix:${PHPSOCK}; }
error_page 404 /index.php;
NGINX
ln -sf /etc/nginx/sites-available/boxflow /etc/nginx/sites-enabled/boxflow
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl reload nginx

ufw default deny incoming
ufw allow from 10.1.30.0/24 to any port 22 proto tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

install -m 750 "$(dirname "$0")/linux_02_mentes.sh" /usr/local/bin/linux_mentes.sh
printf '[client]\nuser=root\n' > /root/.my.cnf && chmod 600 /root/.my.cnf
( crontab -l 2>/dev/null | grep -v linux_mentes; echo "30 2 * * * /usr/local/bin/linux_mentes.sh >> /var/log/boxflow_mentes.log 2>&1" ) | crontab -
echo "BP-LINSRV kesz: https://www.boxflow.hu"

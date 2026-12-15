#!/bin/bash
set -euo pipefail
dnf update -y
dnf install -y nginx
systemctl enable nginx
mkdir -p /var/www/routeride
chown -R nginx:nginx /var/www/routeride
cat >/etc/nginx/conf.d/routeride.conf <<'NGINX'
server {
    listen 80 default_server;
    server_name _;
    root /var/www/routeride;
    index index.html;
    location / { try_files $uri $uri/ /index.html; }
    location ~* \.(js|css|json)$ { add_header Cache-Control "no-store"; }
}
NGINX
nginx -t
systemctl restart nginx

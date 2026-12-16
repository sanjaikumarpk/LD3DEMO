#!/bin/bash
set -euo pipefail

dnf update -y
dnf install -y nginx unzip
mkdir -p /var/www/routeride
chown -R nginx:nginx /var/www/routeride

cat >/etc/nginx/conf.d/routeride.conf <<'NGINX'
server {
    listen 80 default_server;
    server_name _;
    root /var/www/routeride;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }
}
NGINX

nginx -t
systemctl enable nginx
systemctl start nginx

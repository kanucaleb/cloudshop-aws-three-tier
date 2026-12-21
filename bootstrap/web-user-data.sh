#!/bin/bash
set -euo pipefail

exec > >(tee -a /var/log/cloudshop-web-bootstrap.log) 2>&1

echo "Starting CloudShop web-tier configuration"

# Install the Nginx configuration packaged in our custom AMI
cp /opt/cloudshop/cloudshop-nginx.conf /etc/nginx/conf.d/cloudshop.conf

# Remove the default server configuration if present
rm -f /etc/nginx/conf.d/default.conf

# Validate the Nginx configuration
nginx -t

# Enable and start Nginx
systemctl enable --now nginx

echo "CloudShop web-tier bootstrap completed"
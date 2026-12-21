#!/bin/bash
set -euo pipefail

# Record startup activity for troubleshooting
exec > >(tee -a /var/log/cloudshop-bootstrap.log) 2>&1

echo "Starting CloudShop application configuration"

# Create the configuration directory
mkdir -p /etc/cloudshop

# Write runtime environment variables
cat > /etc/cloudshop/app.env <<'EOF'
PORT=3000
AWS_REGION=eu-west-2
DB_HOST=${db_host}
DB_NAME=${db_name}
DB_SECRET_ARN=${db_secret_arn}
DB_CA_CERT_PATH=/etc/ssl/certs/global-bundle.pem
EOF

# Restrict access to the configuration file
chown root:cloudshop /etc/cloudshop/app.env
chmod 640 /etc/cloudshop/app.env

# Register the application service
cp /opt/cloudshop/cloudshop-app.service \
  /etc/systemd/system/cloudshop-app.service

systemctl daemon-reload

# Start the backend
systemctl enable --now cloudshop-app.service

echo "CloudShop application bootstrap completed"
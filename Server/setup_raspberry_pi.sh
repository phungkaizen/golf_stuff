#!/usr/bin/env bash

set -euo pipefail

APP_DIR="${APP_DIR:-/var/www/golf_stuff}"
WEB_ROOT="${WEB_ROOT:-/var/www/html}"
DB_NAME="${DB_NAME:-test_database}"
DB_USER="${DB_USER:-user}"
DB_PASSWORD="${DB_PASSWORD:-password}"

if [[ "${EUID}" -ne 0 ]]; then
	echo "Run this script with sudo: sudo bash Server/setup_raspberry_pi.sh"
	exit 1
fi

if [[ ! -f "Server/public/index.php" ]]; then
	echo "Run this from the golf_stuff repository root."
	exit 1
fi

echo "Installing Apache, PHP, and MariaDB packages..."
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
	apache2 \
	libapache2-mod-php \
	mariadb-server \
	php \
	php-cli \
	php-mysql

echo "Enabling Apache rewrite support..."
a2enmod rewrite

echo "Copying application files to ${APP_DIR}..."
mkdir -p "${APP_DIR}"
rsync -a --delete \
	--exclude ".git" \
	--exclude "Applications" \
	./ "${APP_DIR}/"
chown -R www-data:www-data "${APP_DIR}"

echo "Pointing Apache document root at ${APP_DIR}/Server/public..."
cat > /etc/apache2/sites-available/golf_stuff.conf <<APACHECONF
<VirtualHost *:80>
	ServerName golfserver.local
	DocumentRoot ${APP_DIR}/Server/public

	<Directory ${APP_DIR}/Server/public>
		AllowOverride All
		Require all granted
	</Directory>

	ErrorLog \${APACHE_LOG_DIR}/golf_stuff_error.log
	CustomLog \${APACHE_LOG_DIR}/golf_stuff_access.log combined
</VirtualHost>
APACHECONF

a2dissite 000-default.conf >/dev/null
a2ensite golf_stuff.conf >/dev/null

echo "Creating MariaDB database and app user if they do not exist..."
mysql <<SQL
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
SQL

echo "Restarting services..."
systemctl enable --now apache2 mariadb
systemctl restart apache2

if command -v ufw >/dev/null 2>&1; then
	ufw allow 'Apache' || true
fi

echo "Done. Test the API with: curl http://localhost/test"

#!/bin/bash

# === Variables par défaut ===
DB_NAME=${DB_NAME:-wordpress}
DB_USER=${DB_USER:-wp_user}
DB_PASSWORD=${DB_PASSWORD:?Please set DB_PASSWORD via -e}

AUTOINDEX=${AUTOINDEX:-off}

# === Démarrage MariaDB ===
service mariadb start

# === Création DB et utilisateur WordPress ===
mysql -u root <<MYSQL_SCRIPT
CREATE DATABASE IF NOT EXISTS ${DB_NAME};
CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%';
FLUSH PRIVILEGES;
MYSQL_SCRIPT

# === Lancement PHP-FPM ===
service php7.4-fpm start || service php-fpm start

# === Gestion autoindex Nginx ===
if [ "$AUTOINDEX" = "on" ]; then
    sed -i 's/autoindex off;/autoindex on;/g' /etc/nginx/sites-available/default
else
    sed -i 's/autoindex on;/autoindex off;/g' /etc/nginx/sites-available/default
fi

# === Démarrage Nginx ===
nginx -g "daemon off;"

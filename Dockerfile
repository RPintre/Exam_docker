FROM debian:bullseye

ENV DEBIAN_FRONTEND=noninteractive
ENV AUTOINDEX=off

# === Installer services ===
RUN apt-get update && apt-get install -y \
    nginx \
    mariadb-server \
    php-fpm php-mysql php-mbstring php-zip php-gd php-xml php-curl \
    wget curl unzip openssl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# === SSL auto-signé ===
RUN mkdir -p /etc/nginx/ssl && \
    openssl req -x509 -nodes -days 365 \
        -newkey rsa:2048 \
        -subj "/C=FR/ST=Occitanie/L=Montpellier/O=homemde/OU=homemade/CN=localhost" \
        -keyout /etc/nginx/ssl/server.key \
        -out /etc/nginx/ssl/server.crt

# === WordPress ===
RUN wget https://wordpress.org/latest.tar.gz -P /var/www && \
    tar -xzf /var/www/latest.tar.gz -C /var/www && \
    rm /var/www/latest.tar.gz

# === phpMyAdmin ===
RUN curl -L https://www.phpmyadmin.net/downloads/phpMyAdmin-latest-all-languages.tar.gz \
    -o /var/www/phpmyadmin.tar.gz && \
    tar -xzf /var/www/phpmyadmin.tar.gz -C /var/www && \
    mkdir -p /var/www/phpmyadmin && \
    mv /var/www/phpMyAdmin-*/* /var/www/phpmyadmin && \
    rm -rf /var/www/phpMyAdmin-* && \
    rm /var/www/phpmyadmin.tar.gz

# === Permissions ===
RUN chown -R www-data:www-data /var/www/*

# === Copier Nginx et script de démarrage ===
COPY srcs/nginx.conf /etc/nginx/sites-available/default
COPY srcs/start.sh /start.sh
COPY srcs/index.php /var/www/index.php
RUN chmod +x /start.sh

# === Test de autoindex ===
RUN mkdir -p /var/www/testfolder
RUN touch /var/www/testfolder/testfile.txt


EXPOSE 80 443

CMD ["bash", "/start.sh"]

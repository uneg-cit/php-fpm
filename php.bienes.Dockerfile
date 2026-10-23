ARG PHP_VERSION="8.3"

FROM php:${PHP_VERSION}-fpm-alpine

# 1. Instalación de dependencias de sistema y librerías de desarrollo (adaptado a Alpine)
RUN apk add --no-cache \
    git \
    curl \
    zip \
    unzip \
    wget \
    gnupg \
    ca-certificates \
    pcre2-dev \
    curl-dev \
    zlib-dev \
    libpng-dev \
    oniguruma-dev \
    libpq-dev \
    libxml2-dev \
    libxslt-dev \
    libzip-dev \
    freetype-dev \
    jpeg-dev \
    libjpeg-turbo-dev \
    icu-dev \
    libxrender \
    fontconfig \
    libx11-dev \
    libxtst \
    libjpeg-turbo \
    openjdk21-jre-headless \
    bash \
    autoconf \
    build-base \
    linux-headers \
    gcompat \
    libstdc++ \
    && docker-php-ext-configure gd --enable-gd --with-freetype --with-jpeg \
    && docker-php-ext-install \
    curl \
    gd \
    mbstring \
    pgsql \
    xml \
    xsl \
    zip \
    pdo_pgsql \
    exif \
    fileinfo \
    pcntl \
    bcmath \
    intl \
    sockets \
    && docker-php-ext-enable \
    curl \
    gd \
    mbstring \
    pgsql \
    xml \
    xsl \
    zip \
    pdo_pgsql \
    exif \
    fileinfo \
    pcntl \
    bcmath \
    intl \
    sockets \
    && rm -rf /var/cache/apk/* /var/lib/apk/*

# 2. Xdebug
RUN cd /tmp \
    && wget https://xdebug.org/files/xdebug-3.4.2.tgz \
    && tar -xzf xdebug-3.4.2.tgz \
    && cd xdebug-3.4.2 \
    && phpize \
    && ./configure \
    && make \
    && make install \
    && docker-php-ext-enable xdebug \
    && rm -rf /tmp/xdebug-3.4.2*

# 3. Herramientas de PDF e Imagen (wkhtmltopdf)
RUN wget https://github.com/h4cc/wkhtmltopdf-amd64/blob/master/bin/wkhtmltopdf-amd64?raw=true -O /usr/bin/wkhtmltopdf && \
    chmod +x /usr/bin/wkhtmltopdf && \
    chown root:root /usr/bin/wkhtmltopdf && \
    chmod 755 /usr/bin/wkhtmltopdf && \
    wget https://github.com/h4cc/wkhtmltoimage-amd64/blob/master/bin/wkhtmltoimage-amd64?raw=true -O /usr/bin/wkhtmltoimage && \
    chmod +x /usr/bin/wkhtmltoimage && \
    chown root:root /usr/bin/wkhtmltoimage && \
    chmod 755 /usr/bin/wkhtmltoimage

# Crear directorio de trabajo
RUN mkdir -p /var/www/html && \
    chmod -R 750 /var/www/html && \
    chown -R www-data:www-data /var/www/html && \
    echo "listen = 9000" | tee -a /usr/local/etc/php-fpm.d/www.conf

WORKDIR /var/www/html


# Configurar logs de PHP-FPM
RUN echo "[global]" > /usr/local/etc/php-fpm.d/docker.conf && \
    echo "error_log = /var/log/php/php-fpm-error.log" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "[www]" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "access.log = /var/log/php/php-fpm-access.log" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "slowlog = /var/log/php/php-fpm-slow.log" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "request_slowlog_timeout = 10s" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "request_slowlog_trace_depth = 20" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "catch_workers_output = yes" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "decorate_workers_output = no" >> /usr/local/etc/php-fpm.d/docker.conf && \
    echo "listen = 0.0.0.0:9000" >> /usr/local/etc/php-fpm.d/www.conf

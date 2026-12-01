ARG PHP_VERSION="8.3"
ARG WKHTMLTOX_VERSION="0.12.6.1-3"

FROM php:${PHP_VERSION}-fpm-trixie

ARG WKHTMLTOX_VERSION

RUN set -eux; \
    test "$(dpkg --print-architecture)" = "amd64" || { echo "Only linux/amd64 is supported" >&2; exit 1; }; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        autoconf \
        bash \
        build-essential \
        ca-certificates \
        curl \
        fontconfig \
        git \
        gnupg \
        libcurl4-openssl-dev \
        libfreetype6-dev \
        libicu-dev \
        libjpeg62-turbo \
        libjpeg62-turbo-dev \
        libonig-dev \
        libpcre2-dev \
        libpng-dev \
        libpq-dev \
        libstdc++6 \
        libx11-dev \
        libxrender1 \
        libxtst6 \
        libxml2-dev \
        libxslt1-dev \
        libzip-dev \
        linux-libc-dev \
        openjdk-21-jre-headless \
        pkg-config \
        unzip \
        wget \
        zip \
        zlib1g-dev; \
    WKHTMLTOX_FILE="wkhtmltox_${WKHTMLTOX_VERSION}.bookworm_amd64.deb"; \
    wget -q "https://github.com/wkhtmltopdf/packaging/releases/download/${WKHTMLTOX_VERSION}/${WKHTMLTOX_FILE}" -O "/tmp/${WKHTMLTOX_FILE}"; \
    echo "98ba0d157b50d36f23bd0dedf4c0aa28c7b0c50fcdcdc54aa5b6bbba81a3941d  /tmp/${WKHTMLTOX_FILE}" | sha256sum -c -; \
    apt-get install -y --no-install-recommends "/tmp/${WKHTMLTOX_FILE}"; \
    rm -f "/tmp/${WKHTMLTOX_FILE}"; \
    pecl install xdebug-3.5.3; \
    docker-php-ext-enable xdebug; \
    printf '%s\n' 'xdebug.mode=off' > /usr/local/etc/php/conf.d/99-xdebug.ini; \
    docker-php-ext-configure gd --with-freetype --with-jpeg; \
    docker-php-ext-install -j"$(nproc)" \
        curl gd mbstring pgsql xml xsl zip pdo_pgsql exif fileinfo pcntl bcmath intl sockets; \
    docker-php-ext-enable \
        curl gd mbstring pgsql xml xsl zip pdo_pgsql exif fileinfo pcntl bcmath intl sockets; \
    command -v wkhtmltopdf; \
    command -v wkhtmltoimage; \
    wkhtmltopdf --version | grep -F 'with patched qt'; \
    java -version; \
    rm -rf /var/lib/apt/lists/*

# Debian uses glibc natively; Alpine-only gcompat is unnecessary.
# shortcut: wkhtmltox is archived; replace it when the application no longer needs legacy rendering.
RUN mkdir -p /var/log/php \
    && chown -R www-data:www-data /var/log/php \
    && printf '%s\n' \
        '[global]' \
        'daemonize = no' \
        'pid = /tmp/php-fpm.pid' \
        'error_log = /var/log/php/php-fpm-error.log' \
        '' \
        '[www]' \
        'listen = 9000' \
        'access.log = /var/log/php/php-fpm-access.log' \
        'slowlog = /var/log/php/php-fpm-slow.log' \
        'request_slowlog_timeout = 10s' \
        'request_slowlog_trace_depth = 20' \
        'catch_workers_output = yes' \
        'decorate_workers_output = no' \
        'clear_env = no' \
        'php_admin_flag[display_errors] = off' \
        'php_admin_flag[display_startup_errors] = off' \
        'php_admin_flag[log_errors] = on' \
        'php_admin_flag[expose_php] = off' \
        'php_admin_flag[zend.exception_ignore_args] = on' \
        'php_admin_value[error_log] = /var/log/php/php-error.log' \
        > /usr/local/etc/php-fpm.d/docker.conf

WORKDIR /var/www/html
USER www-data

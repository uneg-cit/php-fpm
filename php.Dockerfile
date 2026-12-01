ARG PHP_VERSION="8.3"

FROM php:${PHP_VERSION}-fpm-trixie AS build

RUN test "$(dpkg --print-architecture)" = "amd64" || { echo "Only linux/amd64 is supported" >&2; exit 1; }

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        libcurl4-openssl-dev \
        libonig-dev \
        libpcre2-dev \
        libpq-dev \
        libxml2-dev \
        libxslt1-dev \
        libzip-dev \
        libpng-dev \
        libfreetype6-dev \
        libjpeg62-turbo-dev \
        zlib1g-dev \
        $PHPIZE_DEPS \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        curl gd mbstring pgsql xml xsl zip pdo_pgsql exif fileinfo \
    && docker-php-ext-enable \
        curl gd mbstring pgsql xml xsl zip pdo_pgsql exif fileinfo \
    && rm -rf /var/lib/apt/lists/*

FROM php:${PHP_VERSION}-fpm-trixie

RUN test "$(dpkg --print-architecture)" = "amd64" || { echo "Only linux/amd64 is supported" >&2; exit 1; }

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        libcurl4t64 \
        libfreetype6 \
        libjpeg62-turbo \
        libonig5 \
        libpcre2-8-0 \
        libpng16-16t64 \
        libpq5 \
        libxml2 \
        libxslt1.1 \
        libzip5 \
        zlib1g \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /usr/local/lib/php/extensions/ /usr/local/lib/php/extensions/
COPY --from=build /usr/local/etc/php/conf.d/ /usr/local/etc/php/conf.d/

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

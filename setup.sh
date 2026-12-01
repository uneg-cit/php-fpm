#!/bin/bash
# Script de inicialización - Ejecutar una sola vez antes del primer docker compose up

echo "🚀 Inicializando configuraciones..."

umask 077
CURRENT_UID="$(id -u)"
if [ "$CURRENT_UID" -eq 0 ]; then
    echo "❌ Ejecuta setup.sh sin sudo; usará sudo solo para los directorios escribibles." >&2
    exit 1
fi

if [ ! -d "app/storage" ]; then
    echo "❌ No existe app/storage; crea el proyecto antes de inicializar Compose." >&2
    exit 1
fi

if [ -f "docker-compose.override.yaml" ] && grep -Eq '^[[:space:]]+user:' docker-compose.override.yaml; then
    echo "❌ docker-compose.override.yaml define user; quita ese override para conservar 33:33." >&2
    exit 1
fi

if [ -L ".env" ]; then
    echo "❌ .env no puede ser un enlace simbólico." >&2
    exit 1
fi

if [ -f ".env" ]; then
    ENV_TMP="$(mktemp .env.XXXXXX)" || exit 1
    if ! awk '
        /^[[:space:]]*HOST_UID[[:space:]]*=/ { next }
        /^[[:space:]]*HOST_GID[[:space:]]*=/ { next }
        { print }
    ' .env > "$ENV_TMP"; then
        rm -f "$ENV_TMP"
        echo "❌ No se pudo actualizar .env." >&2
        exit 1
    fi
    if ! mv "$ENV_TMP" .env; then
        rm -f "$ENV_TMP"
        echo "❌ No se pudo actualizar .env." >&2
        exit 1
    fi
fi

mkdir -p \
    data/nginx \
    data/php \
    data/logs/nginx \
    data/logs/php \
    data/laravel/bootstrap/cache

# Copiar templates si no existen
if [ ! -f "data/nginx/default.conf" ]; then
    echo "📄 Copiando template de nginx..."
    cp data/nginx/default.conf.template data/nginx/default.conf
    echo "✅ data/nginx/default.conf creado"
fi

if [ ! -f "data/nginx/nginx.conf" ]; then
    echo "📄 Copiando configuración principal de nginx..."
    cp data/nginx/nginx.conf.template data/nginx/nginx.conf
    echo "✅ data/nginx/nginx.conf creado"
fi

if [ ! -f "data/php/php.ini" ]; then
    echo "📄 Copiando template de php.ini..."
    cp data/php/php.ini.template data/php/php.ini
    echo "✅ data/php/php.ini creado"
fi

WRITABLE_DIRS=(
    app/storage
    data/logs/nginx
    data/logs/php
    data/laravel/bootstrap/cache
)
READONLY_CONFIGS=(
    data/nginx/default.conf
    data/nginx/nginx.conf
    data/php/php.ini
)
if ! sudo chgrp -R 33 "${WRITABLE_DIRS[@]}" \
    || ! sudo chgrp 33 "${READONLY_CONFIGS[@]}" \
    || ! sudo chmod -R u=rwX,g=rwX,o= "${WRITABLE_DIRS[@]}" \
    || ! sudo chmod 2770 "${WRITABLE_DIRS[@]}" \
    || ! chmod 640 "${READONLY_CONFIGS[@]}"; then
    echo "❌ No se pudieron asignar los permisos al UID/GID fijo 33:33." >&2
    exit 1
fi

echo ""
echo "✨ Listo! Ahora puedes ejecutar:"
echo "   docker compose pull && docker compose up -d"
echo ""
echo "📁 Configuraciones disponibles en ./data/ para personalizar"

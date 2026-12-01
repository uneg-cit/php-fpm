# Nginx + PHP-FPM Docker Stack

Stack con Nginx sin root y PHP-FPM sobre Debian Trixie.
Las imágenes se construyen y publican únicamente para Linux amd64 (`linux/amd64`).

## 🚀 Uso Rápido

### 1. Inicializar carpetas y configuraciones
```bash
./setup.sh
```

### 2. Descargar imágenes e iniciar servicios
```bash
docker compose pull
docker compose up -d
```

### 3. Ver logs
Nginx y PHP escriben en archivos del host, no en `docker compose logs`. No hay volúmenes Docker nombrados; se montan carpetas del host.

## 📁 Estructura

```
.
├── docker-compose.yaml          # Orquestación
├── php.Dockerfile              # PHP-FPM Debian, extensiones y usuario no-root
├── php.bienes.Dockerfile       # Variante Bienes con Java, Xdebug y wkhtmltox
├── setup.sh                    # Script de inicialización
├── app/                        # Tu proyecto PHP (montado en solo lectura)
│   └── storage/                # PHP puede escribir aquí; Nginx solo lectura
└── data/
    ├── nginx/
    │   ├── nginx.conf           # Configuración principal de Nginx
    │   └── default.conf        # Configuración de Nginx
    ├── php/
    │   └── php.ini             # Configuración de PHP
    ├── logs/
    │   ├── nginx/              # Logs de Nginx
    │   └── php/                # Logs de PHP/PHP-FPM
    └── laravel/
        └── bootstrap/cache/    # Caché escribible de Laravel
```

## 📋 Archivos de Logs

Archivos persistentes en el host:

- `data/logs/nginx/nginx-access.log` y `nginx-error.log`
- `data/logs/php/php-error.log`
- `data/logs/php/php-fpm-error.log`, `php-fpm-access.log` y `php-fpm-slow.log`

Seguirlos desde el host:

```bash
tail -f data/logs/nginx/nginx-access.log
tail -f data/logs/php/php-error.log
```

`app/storage/` persiste dentro del proyecto: PHP la monta con escritura y Nginx en solo lectura, mientras el resto de `app/` sigue en solo lectura. `data/laravel/bootstrap/cache/` continúa separado y escribible por PHP. `setup.sh` genera `docker-compose.override.yaml` (ignorado por Git) con tu UID/GID para que los contenedores escriban según los permisos del usuario local, sin `chmod 777`.

El Compose base usa `33:33` y no interpola `HOST_UID`, por lo que un `HOST_UID=0` en el entorno no puede convertir los servicios en root. No ejecutes `setup.sh` con `sudo`.

Si conservas un `.env` de una versión anterior, `setup.sh` elimina sus entradas `HOST_UID`/`HOST_GID` y mantiene las demás opciones.

Si una instalación anterior guardó Laravel storage en un volumen Docker, cópialo a `app/storage/`; Compose deja los volúmenes antiguos intactos, pero ya no los monta. No los borres hasta verificar la copia.

## ⚙️ Configuración

### Cambiar versión de PHP
```bash
PHP_VERSION=8.2 docker compose pull
PHP_VERSION=8.2 docker compose up -d
```
Las imágenes se publican para PHP 8.2–8.5; se retiró PHP 8.1.

### Personalizar configuraciones
Edita los archivos en `data/`:
- `data/nginx/default.conf` - Virtual host de Nginx
- `data/nginx/nginx.conf` - Configuración principal; logs globales
- `data/php/php.ini` - Configuración de PHP

La plantilla establece `display_errors = Off`; el pool PHP-FPM también lo fuerza aunque un `php.ini` local antiguo lo active. Xdebug permanece instalado en la imagen Bienes pero deshabilitado por defecto (`xdebug.mode=off`).

### Reiniciar después de cambios
```bash
docker compose restart nginx
docker compose restart php
```

## 🐛 Troubleshooting

Si los contenedores no inician porque faltan configuraciones:
```bash
./setup.sh  # Crea las configuraciones desde templates
docker compose up -d
```

## 📦 Extensiones PHP Instaladas

- curl
- gd (con freetype/jpeg)
- mbstring
- pgsql
- xml
- xsl
- zip
- pdo_pgsql
- exif
- fileinfo

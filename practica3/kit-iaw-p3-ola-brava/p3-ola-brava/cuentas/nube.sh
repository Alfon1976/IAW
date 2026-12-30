#!/usr/bin/env bash
set -euo pipefail

# Cargar variables de .env
set -a
source .env
set +a

# Crear la base de datos y el usuario en MariaDB si no existen
docker compose exec -T db mariadb -uroot -p"$BD_ROOT_CLAVE" << SQL
CREATE DATABASE IF NOT EXISTS nube CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS 'nube'@'%' IDENTIFIED BY '${NUBE_BD_CLAVE}';
GRANT ALL PRIVILEGES ON nube.* TO 'nube'@'%';
FLUSH PRIVILEGES;
SQL

# Atajo para ejecutar occ dentro del contenedor
occ() {
  docker compose exec -T -u www-data nube php occ "$@"
}

# Instalar Nextcloud
occ maintenance:install \
  --database=mysql \
  --database-host=db \
  --database-name=nube \
  --database-user=nube \
  --database-pass="$NUBE_BD_CLAVE" \
  --admin-user=admin \
  --admin-pass="$NUBE_ADMIN_CLAVE"

# Dominio de confianza
occ config:system:set trusted_domains 1 \
  --value="nube.localhost:8471"

# Dirección de la nube
occ config:system:set overwrite.cli.url \
  --value="http://nube.localhost:8471"

# Instalar las aplicaciones
for app in calendar contacts deck; do
    occ app:install "$app" || true
    occ app:enable "$app" || true
done

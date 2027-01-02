#!/usr/bin/env bash
set -euo pipefail

# Cargar variables de .env
set -a
source .env
set +a

# URL pública desde la que tu navegador accede a Keycloak (ajústala si usas otro subdominio/puerto)
SSO_URL="${SSO_URL:-http://sso.localhost:8471}"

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

# Atajo para ejecutar kcadm.sh dentro del contenedor sso
kc() {
  docker compose exec -T sso /opt/keycloak/bin/kcadm.sh "$@"
}

# Instalar Nextcloud (ignora error si ya está instalado)
occ maintenance:install \
  --database=mysql \
  --database-host=db \
  --database-name=nube \
  --database-user=nube \
  --database-pass="$NUBE_BD_CLAVE" \
  --admin-user=admin \
  --admin-pass="$NUBE_ADMIN_CLAVE" || true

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

echo "— A6: Keycloak —"

# Autenticarse como administrador
kc config credentials \
  --server http://localhost:8080 \
  --realm master \
  --user admin \
  --password "$SSO_ADMIN_CLAVE"

# Crear el realm y sus recursos solo si no existen todavía
if ! kc get realms/olabrava >/dev/null 2>&1; then
    kc create realms \
      -s realm=olabrava \
      -s enabled=true \
      -s displayName="Ola Brava"

    # Configurar idioma
    kc update realms/olabrava \
      -s internationalizationEnabled=true \
      -s 'supportedLocales=["es","en"]' \
      -s defaultLocale=es

    # Crear grupos
    kc create groups -r olabrava -s name=direccion
    kc create groups -r olabrava -s name=monitores

    # Crear Nerea
    kc create users -r olabrava \
      -s username=nerea \
      -s email=nerea@olabrava.localhost \
      -s firstName=Nerea \
      -s lastName=Campos \
      -s emailVerified=true \
      -s enabled=true

    kc set-password -r olabrava \
      --username nerea \
      --new-password "$CLAVE_PERSONAL"

    # Buscar identificadores de Nerea y direccion
    u=$(kc get users -r olabrava -q username=nerea \
      --fields id --format csv --noquotes)

    g=$(kc get groups -r olabrava -q search=direccion \
      --fields id --format csv --noquotes)

    # Meter Nerea en direccion
    kc update users/$u/groups/$g -r olabrava \
      -s realm=olabrava \
      -s userId=$u \
      -s groupId=$g -n

    # Crear Tomás e Irene
    for persona in tomas irene; do
        if [ "$persona" = "tomas" ]; then
            nombre="Tomás"
            apellido="Vera"
        else
            nombre="Irene"
            apellido="Lago"
        fi

        kc create users -r olabrava \
          -s username="$persona" \
          -s email="$persona@olabrava.localhost" \
          -s firstName="$nombre" \
          -s lastName="$apellido" \
          -s emailVerified=true \
          -s enabled=true

        kc set-password -r olabrava \
          --username "$persona" \
          --new-password "$CLAVE_PERSONAL"

        u=$(kc get users -r olabrava -q username="$persona" \
          --fields id --format csv --noquotes)

        g=$(kc get groups -r olabrava -q search=monitores \
          --fields id --format csv --noquotes)

        kc update users/$u/groups/$g -r olabrava \
          -s realm=olabrava \
          -s userId=$u \
          -s groupId=$g -n
    done

    # Paso 3: Crear el cliente Nextcloud
    kc create clients -r olabrava \
      -s clientId=nextcloud \
      -s enabled=true \
      -s protocol=openid-connect \
      -s publicClient=false \
      -s standardFlowEnabled=true \
      -s secret="$CLIENTE_SECRETO" \
      -s 'redirectUris=["http://nube.localhost"]'

    # Paso 4: Configurar el mapper de grupos
    c=$(kc get clients -r olabrava -q clientId=nextcloud \
      --fields id --format csv --noquotes)

    kc create clients/$c/protocol-mappers/models -r olabrava \
      -s name=groups \
      -s protocol=openid-connect \
      -s protocolMapper=oidc-group-membership-mapper \
      -s consentRequired=false \
      -s 'config={"full.path":"false","id.token.claim":"true","access.token.claim":"true","userinfo.token.claim":"true","claim.name":"groups"}'
fi

# Paso 5: Preparar Nextcloud para Keycloak
occ app:install user_oidc || true
occ app:enable user_oidc || true

occ config:app:set user_oidc allow_insecure_http --value=1 --type=boolean
occ config:system:set allow_local_remote_servers --value=true --type=boolean

# Paso 6: Crear el proveedor OpenID Connect
occ user_oidc:provider "Keycloak" \
  --clientid="nextcloud" \
  --clientsecret="$CLIENTE_SECRETO" \
  --discoveryuri="${SSO_URL}/realms/olabrava/.well-known/openid-configuration" \
  --scope="openid profile email" \
  --mapping-uid="preferred_username" \
  --mapping-display-name="name" \
  --mapping-email="email" \
  --mapping-groups="groups" \
  --group-provisioning=1 \
  --check-bearer=0

echo "¡Configuración completada! Ya puedes probar el inicio de sesión en http://nube.localhost:8471"

echo "— A★: Lucía y el campamento —"

# Crear a Lucía
kc create users -r olabrava \
  -s username=lucia \
  -s email=lucia@olabrava.localhost \
  -s firstName=Lucía \
  -s lastName=Sol \
  -s emailVerified=true \
  -s enabled=true

kc set-password -r olabrava \
  --username lucia \
  --new-password "$CLAVE_PERSONAL"

# Buscar identificador de Lucía
u=$(kc get users -r olabrava -q username=lucia \
  --fields id --format csv --noquotes)

# Buscar grupo monitores
g=$(kc get groups -r olabrava -q search=monitores \
  --fields id --format csv --noquotes)

# Añadir Lucía a monitores
kc update users/$u/groups/$g -r olabrava \
  -s realm=olabrava -s userId=$u -s groupId=$g -n

# Crear grupo campamento
kc create groups -r olabrava -s name=campamento

# Buscar grupo campamento
g=$(kc get groups -r olabrava -q search=campamento \
  --fields id --format csv --noquotes)

# Añadir Lucía
kc update users/$u/groups/$g -r olabrava \
  -s realm=olabrava -s userId=$u -s groupId=$g -n

# Añadir Tomás
t=$(kc get users -r olabrava -q username=tomas \
  --fields id --format csv --noquotes)

kc update users/$t/groups/$g -r olabrava \
  -s realm=olabrava -s userId=$t -s groupId=$g -n


echo "— A★: configuración de Nextcloud —"

# Trabajos en segundo plano mediante cron
occ background:cron

# Caché local APCu
occ config:system:set memcache.local \
  --value='\OC\Memcache\APCu'

# Región telefónica España
occ config:system:set default_phone_region \
  --value=ES



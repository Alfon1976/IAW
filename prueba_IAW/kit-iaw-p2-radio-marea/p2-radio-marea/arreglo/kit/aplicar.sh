#!/usr/bin/env bash
# Ejecutar desde la carpeta kit:  bash aplicar.sh
set -e
cd "$(dirname "$0")"
env=servidor/radio.env
p=$(sed -n "s/^CREATE USER IF NOT EXISTS 'radio_web'@'%' IDENTIFIED BY '\([^']*\)'.*/\1/p" sql/usuarios.sql)
[ -n "$p" ] && [ -f "$env" ] || { echo "No encuentro la clave en sql/usuarios.sql o falta $env"; exit 1; }
cp "$env" "$env.bak"
for par in "DB_USER=radio_web" "DB_PASS=$p"; do
  k=${par%%=*}
  if grep -q "^$k=" "$env"; then sed -i.tmp "s|^$k=.*|$par|" "$env"; else printf '\n%s\n' "$par" >> "$env"; fi
done
rm -f "$env.tmp"
./practica.sh sql
docker compose up -d --force-recreate
sleep 15
./practica.sh comprobar c

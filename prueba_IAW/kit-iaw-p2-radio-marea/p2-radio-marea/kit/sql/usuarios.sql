-- ✍️ C1 · Los usuarios de la base de datos de Radio Marea (UD6, apartado 3).
-- Se aplica como root, dentro del servidor de MariaDB, con: ./practica.sh sql
-- Lo puedes aplicar todas las veces que quieras: por eso cada orden empieza con «IF NOT EXISTS» / «IF EXISTS».

-- 👀 Ejemplo: un usuario para las copias de seguridad, que solo lee. Así se crea, y así se le da permiso.
CREATE USER IF NOT EXISTS 'radio_copias'@'%' IDENTIFIED BY 'copia-de-la-marea-2026';
GRANT SELECT ON radio.* TO 'radio_copias'@'%';

-- ✍️ C1.1 · El usuario de la web y de la API: radio_web, con una contraseña larga (la tuya).
--          La web y la API solo LEEN la parrilla y los podcasts: los permisos justos, solo en la base radio.
--          La web y la API están en OTROS ordenadores (php, app), no en el de la base de datos.


-- CREATE USER IF NOT EXISTS 'radio_web'@'%' IDENTIFIED BY 'PonAqui-Tu-
-- Contraseña-Larga-2026';

-- GRANT SELECT ON radio.* TO 'radio_web'@'%';




CREATE USER IF NOT EXISTS 'radio_web'@'%' IDENTIFIED BY 'RadioMarea-Web-2026-Segura';
GRANT SELECT ON radio.* TO 'radio_web'@'%';















-- 1. Edita sql/usuarios.sql

-- Abre sql/usuarios.sql y deja el bloque de radio_web así (asegurándote de poner la misma contraseña exacta que tienes en DB_PASS dentro de servidor/radio.env, y sin ningún otro GRANT para radio_web):
-- sql
-- CREATE USER IF NOT EXISTS 'radio_web'@'%' IDENTIFIED BY 'PonAqui-Tu-Contraseña-Larga-2026';
-- ALTER USER 'radio_web'@'%' IDENTIFIED BY 'PonAqui-Tu-Contraseña-Larga-2026';
-- GRANT SELECT ON radio.* TO 'radio_web'@'%';
-- FLUSH PRIVILEGES;
-- Usa el código con precaución.
-- (Nota: Si antes llegaste a ejecutar en la consola de MariaDB el GRANT SELECT, INSERT, UPDATE, DELETE..., ejecuta primero dentro de MariaDB DROP USER IF EXISTS 'radio_web'@'%'; para limpiarle los permisos anteriores, o pon esa línea DROP USER IF EXISTS 'radio_web'@'%'; al principio del bloque en sql/usuarios.sql antes de crearlo).

-- 2. Aplica el archivo SQL con el script de la práctica

-- En tu terminal (fuera de MariaDB), ejecuta el comando que te indica la pista:
-- bash
-- ./practica.sh sql
-- Usa el código con precaución.

-- 3. Comprueba el bloque C

-- Asegúrate de que servidor/radio.env tiene esa misma contraseña en DB_PASS y ejecuta:
-- bash
-- docker compose up -d --force-recreate
-- ./practica.sh comprobar c





-- ✍️ C1.2 · root solo puede entrar desde el propio servidor de la base de datos.


DROP USER IF EXISTS 'root'@'%';



-- Un usuario es nombre + desde dónde: 'radio_web'@'%' . La web (php) y la API (app)
-- son OTROS contenedores, no el de la base de datos: con 'localhost' no podrían
-- entrar. Por eso '%' .
-- Permisos justos: SELECT ON radio.* , no ON *.* (sería permiso en todas las bases
-- del servidor) ni ALL PRIVILEGES . Si alguien cuela una orden SQL, no podrá cambiar ni
-- borrar nada.
-- Idempotente: IF NOT EXISTS / IF EXISTS permiten repetir el fichero sin error.
-- root@'%': root desde cualquier sitio es la puerta más peligrosa; solo se queda
-- root@localhost .
-- Elige una contraseña larga tuya y apunta la misma en radio.env: la corrección rehace
-- radio.env con DB_USER y DB_PASS sacados de tu usuarios.sql.
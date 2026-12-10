-- ✍️ C1 · Los usuarios de la base de datos de Radio Marea (UD6, apartado 3).
-- Se aplica como root, dentro del servidor de MariaDB, con: ./practica.sh sql
-- Lo puedes aplicar todas las veces que quieras: por eso cada orden empieza con «IF NOT EXISTS» / «IF EXISTS».

-- 👀 Ejemplo: un usuario para las copias de seguridad, que solo lee. Así se crea, y así se le da permiso.
CREATE USER IF NOT EXISTS 'radio_copias'@'%' IDENTIFIED BY 'copia-de-la-marea-2026';
GRANT SELECT ON radio.* TO 'radio_copias'@'%';

-- C1.1: usuario de la web y de la API, solo lectura en la base radio
CREATE USER IF NOT EXISTS 'radio_web'@'%' IDENTIFIED BY 'RadioMarea-Web-2026-Segura';
ALTER USER 'radio_web'@'%' IDENTIFIED BY 'RadioMarea-Web-2026-Segura';
GRANT SELECT ON radio.* TO 'radio_web'@'%';

-- C1.2: root solo desde el propio servidor
DROP USER IF EXISTS 'root'@'%';

ALTER USER 'radio_copias'@'%' IDENTIFIED BY 'copia-de-la-marea-2026';

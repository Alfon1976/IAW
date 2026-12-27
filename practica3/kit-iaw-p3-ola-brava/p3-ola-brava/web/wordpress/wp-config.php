<?php
/**
 * The base configuration for WordPress
 *
 * The wp-config.php creation script uses this file during the installation.
 * You don't have to use the website, you can copy this file to "wp-config.php"
 * and fill in the values.
 *
 * This file contains the following configurations:
 *
 * * Database settings
 * * Secret keys
 * * Database table prefix
 * * ABSPATH
 *
 * @link https://developer.wordpress.org/advanced-administration/wordpress/wp-config/
 *
 * @package WordPress
 */

// ** Database settings - You can get this info from your web host ** //
/** The name of the database for WordPress */
define( 'DB_NAME', 'olabrava' );

/** Database username */
define( 'DB_USER', 'olabrava_app' );

/** Database password */
define( 'DB_PASSWORD', 'OlaBrava-2026' );

/** Database hostname */
define( 'DB_HOST', 'db' );

/** Database charset to use in creating database tables. */
define( 'DB_CHARSET', 'utf8mb4' );

/** The database collate type. Don't change this if in doubt. */
define( 'DB_COLLATE', '' );

/**#@+
 * Authentication unique keys and salts.
 *
 * Change these to different unique phrases! You can generate these using
 * the {@link https://api.wordpress.org/secret-key/1.1/salt/ WordPress.org secret-key service}.
 *
 * You can change these at any point in time to invalidate all existing cookies.
 * This will force all users to have to log in again.
 *
 * @since 2.6.0
 */
define( 'AUTH_KEY',         'Dv:4{y,{1M9p_3q9DZ~tK7DaVyW&:Ts [sb]x=PgF+R5o&;z]BZ-%#s-s^j]Dd$O' );
define( 'SECURE_AUTH_KEY',  ']$lT7QLZbHT8Z<GW$Eai){8If|I(UMI4[C,k /T$2[aQ0)L:)|Pg;>C*;EW;^^%!' );
define( 'LOGGED_IN_KEY',    '`!/g%zO)[a:r)*a{QFY9)7w7#7U$RI F|AR=Z;^_wXHR2a .3c`3)nMwBBdB}~)%' );
define( 'NONCE_KEY',        'MmT_CpsETf~e|C,h@hr|=dacPnb+2/S-z>;kAM lk !A>i#I1J}@I6%1.5eQwutg' );
define( 'AUTH_SALT',        ')EQk76f>#y<g0;j<MZx*M8JHu2tkf)~hV$?jgc8zsU+3v0<-g4{=v0nUrR8J8R+f' );
define( 'SECURE_AUTH_SALT', 'ugsqNKHT$+O:~!orfBmvIArxRy{gvPs&AxKzOBfMPArAy>[Wu#~i4@L9B$KVZ{Gs' );
define( 'LOGGED_IN_SALT',   'aG0uS,` U)]5>B n:a&TPRxQ61!~v:_hc:0aRp3ieQ?cTW!McFGoljtx:&zA5V1-' );
define( 'NONCE_SALT',       'D-(35^-c|<T9UIk2V21!GP_4$SN@IrzBlZ,e<|*J4Qi4/b2[<_}v4;wq(fUWtdTg' );

/**#@-*/

/**
 * WordPress database table prefix.
 *
 * You can have multiple installations in one database if you give each
 * a unique prefix. Only numbers, letters, and underscores please!
 *
 * At the installation time, database tables are created with the specified prefix.
 * Changing this value after WordPress is installed will make your site think
 * it has not been installed.
 *
 * @link https://developer.wordpress.org/advanced-administration/wordpress/wp-config/#table-prefix
 */
$table_prefix = 'ob_';

/**
 * For developers: WordPress debugging mode.
 *
 * Change this to true to enable the display of notices during development.
 * It is strongly recommended that plugin and theme developers use WP_DEBUG
 * in their development environments.
 *
 * For information on other constants that can be used for debugging,
 * visit the documentation.
 *
 * @link https://developer.wordpress.org/advanced-administration/debug/debug-wordpress/
 */
define( 'WP_DEBUG', false );
define( 'DISALLOW_FILE_EDIT', true );

/* Add any custom values between this line and the "stop editing" line. */



/* That's all, stop editing! Happy publishing. */

/** Absolute path to the WordPress directory. */
if ( ! defined( 'ABSPATH' ) ) {
	define( 'ABSPATH', __DIR__ . '/' );
}

/** Sets up WordPress vars and included files. */
require_once ABSPATH . 'wp-settings.php';

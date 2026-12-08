#!/bin/sh

set -eu

WP_PATH="/var/www/html"

# Read Docker secrets
WP_DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

# Validate required environment variables
: "${WP_DB_NAME:?WP_DB_NAME is required}"
: "${WP_DB_USER:?WP_DB_USER is required}"
: "${WP_DB_HOST:?WP_DB_HOST is required}"
: "${DOMAIN_NAME:?DOMAIN_NAME is required}"
: "${WP_TITLE:?WP_TITLE is required}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER is required}"
: "${WP_ADMIN_EMAIL:?WP_ADMIN_EMAIL is required}"
: "${WP_USER:?WP_USER is required}"
: "${WP_USER_EMAIL:?WP_USER_EMAIL is required}"

ADMIN_LOWER=$(printf '%s' "$WP_ADMIN_USER" | tr '[:upper:]' '[:lower:]')

case "$ADMIN_LOWER" in (*admin*)
    echo "ERROR: Administrator username cannot contain 'admin'." >&2
    exit 1
    ;;
esac

# Check passwords
[ -n "$WP_DB_PASSWORD" ] || {
    echo "ERROR: Database password is empty." >&2
    exit 1
}
[ -n "$WP_ADMIN_PASSWORD" ] || {
    echo "ERROR: Admin password is empty." >&2
    exit 1
}
[ -n "$WP_USER_PASSWORD" ] || {
    echo "ERROR: User password is empty." >&2
    exit 1
}

echo "Setting up Wordpress..."

mkdir -p "$WP_PATH"
chown -R www-data:www-data "$WP_PATH"

# Dowload Wordpress if it's not already done
if [ ! -f "$WP_PATH/wp-includes/version.php" ]; then
    echo "Downloading Wordpress..."

    runuser -u www-data -- /usr/local/bin/wp core download \
        --path="$WP_PATH"
fi

# Generate wp-config if it does not exist
if [ ! -f "$WP_PATH/wp-config.php" ]; then
    echo "Creating wp-config.php..."

    runuser -u www-data -- /usr/local/bin/wp config create \
        --dbname="$WP_DB_NAME" \
        --dbuser="$WP_DB_USER" \
        --dbpass="$WP_DB_PASSWORD" \
        --dbhost="$WP_DB_HOST" \
        --dbcharset="utf8mb4" \
        --path="$WP_PATH"
fi

# Wait for MariaDB to be available
echo "Waiting for MariaDB..."

READY=0
ATTEMPT=0

while [ "$ATTEMPT" -lt 30 ]; do
    if runuser -u www-data -- /usr/local/bin/wp db query \
        "SELECT 1" \
        --path="$WP_PATH" \
        >/dev/null 2>&1; then
        READY=1
        break
    fi

    ATTEMPT=$((ATTEMPT + 1))
    sleep 2
done

if [ "$READY" -ne 1 ]; then
    echo "ERROR: MariaDB is not ready." >&2
    exit 1
fi

echo "MariaDB is ready."

# Install WordPress if it's not already done
if ! runuser -u www-data -- /usr/local/bin/wp core is-installed \
    --path="$WP_PATH" >/dev/null 2>&1; then

    echo "Installing WordPress..."

    runuser -u www-data -- /usr/local/bin/wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --path="$WP_PATH"

    echo "WordPress installation complete."
else
    echo "WordPress is already installed."
fi

# Create the second user if it doesn't already exists
if ! runuser -u www-data -- /usr/local/bin/wp user get \
    "$WP_USER" \
    --path="$WP_PATH" >/dev/null 2>&1; then

    echo "Creating WordPress user..."

    runuser -u www-data -- /usr/local/bin/wp user create \
        "$WP_USER" \
        "$WP_USER_EMAIL" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=subscriber \
        --path="$WP_PATH"

    echo "WordPress user created."
else
    echo "WordPress user already exists."
fi

echo "WordPress setup complete"

echo "Starting PHP-FPM..."
exec php-fpm8.2 -F

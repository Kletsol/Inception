#!/bin/sh
set -eu

DATADIR="/var/lib/mysql"
RUNDIR="/run/mysqld"
SOCKET="$RUNDIR/mysqld.sock"
PIDFILE="$RUNDIR/mysqld.pid"
MARKER="$DATADIR/.inception_initialized"
TEMP_PID=""

# Read and validate required configuration
: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"
MYSQL_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
MYSQL_PASSWORD=$(cat /run/secrets/db_password)

[ -n "$MYSQL_ROOT_PASSWORD" ] || {
    echo "ERROR: Root password is empty." >&2
    exit 1
}
[ -n "$MYSQL_PASSWORD" ] || {
    echo "ERROR: Database password is empty." >&2
    exit 1
}

# Restrict SQL identifiers and password characters.
# Passwords must use only the characters listed below.
# Validate database name
case "$MYSQL_DATABASE" in
    ""|*[!a-zA-Z0-9_]*)
        echo "ERROR: Invalid database name." >&2
        exit 1
        ;;
esac

# Validate database user
case "$MYSQL_USER" in
    ""|*[!a-zA-Z0-9_]*)
        echo "ERROR: Invalid database user." >&2
        exit 1
        ;;
esac

# Validate password
case "$MYSQL_ROOT_PASSWORD$MYSQL_PASSWORD" in
    *[!a-zA-Z0-9_@%+=.,:-]*)
        echo "ERROR: Password contains unsupported characters." >&2
        exit 1
        ;;
esac

# Prepare runtime directory
mkdir -p "$RUNDIR"
chown mysql:mysql "$RUNDIR"

# Stop the temporary server if initialization fails
cleanup() {
    status=$?
    trap - 0
    if [ -n "$TEMP_PID" ]; then
        kill -TERM "$TEMP_PID" 2>/dev/null || :
        wait "$TEMP_PID" 2>/dev/null || :
    fi
    exit "$status"
}

# Initialize only if initialization has not completed
if [ ! -f "$MARKER" ]; then
    echo "Initializing MariaDB..."

    # Create system tables on a fresh data directory
    if [ ! -d "$DATADIR/mysql" ]; then
        mariadb-install-db --user=mysql --datadir="$DATADIR"
    fi

    # Start a temporary server accessible only through its Unix socket
    mariadbd \
        --user=mysql \
        --datadir="$DATADIR" \
        --socket="$SOCKET" \
        --pid-file="$PIDFILE" \
        --skip-networking \
        --console &

    TEMP_PID=$!

    trap cleanup 0
    trap 'exit 1' HUP INT TERM

    # Wait until the temporary server is ready
    READY=0
    ATTEMPT=0
    while [ "$ATTEMPT" -lt 30 ]; do
        if mariadb-admin --socket="$SOCKET" -uroot \
            --password="$MYSQL_ROOT_PASSWORD" ping --silent >/dev/null 2>&1; then
            READY=1
            break
        fi
        ATTEMPT=$((ATTEMPT + 1))
        sleep 1
    done
    if [ "$READY" -ne 1 ]; then
        echo "ERROR: MariaDB failed to start." >&2
        exit 1
    fi

    # Detect root authentication method
    if mariadb --socket="$SOCKET" -uroot \
        -e "SELECT 1" >/dev/null 2>&1; then
        ROOT_AUTH=""
    else
        ROOT_AUTH="password"
    fi

    # Configure the database and its application user
        # Configure the database and its application user
    if [ "$ROOT_AUTH" = "password" ]; then
        mariadb --socket="$SOCKET" -uroot \
            --password="$MYSQL_ROOT_PASSWORD" <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
SQL
    else
        mariadb --socket="$SOCKET" -uroot <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
SQL
    fi

    # Stop the temporary server and wait for its termination
    kill -TERM "$TEMP_PID"

    if ! wait "$TEMP_PID"; then
        echo "ERROR: Temporary MariaDB server exited unsuccessfully." >&2
        TEMP_PID=""
        exit 1
    fi
    TEMP_PID=""
    trap - 0 HUP INT TERM

    # Mark initialization as complete
    touch "$MARKER"
    chown mysql:mysql "$MARKER"
    echo "MariaDB initialization complete."
fi

# Run MariaDB as the main container process
if [ "$#" -eq 0 ]; then
    set -- mariadbd --user=mysql
fi

exec "$@"

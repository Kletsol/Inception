*This project has been created as part of the 42 curriculum by lbonnet*

# Inception ⛴️

<span style="color:turquoise">

## 📝 Description
</span>


<span style="color:turquoise">

## 🖥️ Instructions
</span>

This project has a Makefile, allowing you to use different rules serving different purposes:

-> **make install:**
    install the project with all its needed dependencies using uv

-> **make debug:**
    run the main script in debug mode using Python’s built-in debugger

-> **make clean:**
    remove temporary files or caches to keep the project environment clean

-> **make lint:**
    execute flake8 and mypy with mandatory flags

-> **make lint-strict:**
    execute flake8 and mypy -- strict

-> **make run:**
    execute the main script of the project

<span style="color:turquoise">

## 📚 Resources
</span>

Some articles, references and tutorials I used during the elaboration of this project:

- https://blog.stephane-robert.info/docs/conteneurs/moteurs-conteneurs/docker/ :  
An extremely comprehensive tutorial on Docker. How it works, why you should use it...  
basically everything you need to know.

<span style="color:turquoise">

## 🚀 Additional sections
</span>

<span style="color:orange">

### -> Project description
</span>

- Design choices
- Virtual Machines vs Docker
- Secrets vs Environment Variables
- Docker Network vs Host Network
- Docker Volumes vs Bind Mounts


Files structure:

inception  
├── secrets  
│   ├── db_password.txt  
│   ├── db_root_password.txt  
│   ├── wp_admin_password.txt  
│   └── wp_user_password.txt  
├── srcs  
│   ├── requirements  
│   │   ├── mariadb  
│   │   │   ├── conf  
│   │   │   │   └── server.cnf  
│   │   │   ├── tools  
│   │   │   │   └── entrypoint.sh  
│   │   │   └── Dockerfile  
│   │   ├── nginx  
│   │   │   ├── conf  
│   │   │   │   └── nginx.conf  
│   │   │   ├── tools  
│   │   │   │   └── entrypoint.sh  
│   │   │   └── Dockerfile  
│   │   └── wordpress  
│   │       ├── conf  
│   │       │   └── www.conf  
│   │       ├── tools  
│   │       │   └── entrypoint.sh  
│   │       └── Dockerfile  
│   ├── .env  
│   └── docker-compose.yml  
├── DEV_DOC.md  
├── Makefile  
├── README.md  
└── USER_DOC.md




Je travaille actuellement sur un projet dont le but et les consignes de base sont les suivants :
'
This project consists of having you set up a small infrastructure composed of different
services under specific rules. The whole project has to be done in a virtual machine. You
have to use docker compose.
Each Docker image must have the same name as its corresponding service.
Each service has to run in a dedicated container.
For performance reasons, the containers must be built either from the penultimate stable
version of Alpine or Debian. The choice is yours.
You also have to write your own Dockerfiles, one per service. The Dockerfiles must
be called in your docker-compose.yml by your Makefile.
This means you have to build the Docker images of your project yourself. It is then
forbidden to pull ready-made Docker images, as well as using services such as DockerHub
(Alpine/Debian being excluded from this rule).
You then have to set up:
• A Docker container that contains NGINX with TLSv1.2 or TLSv1.3 only.
• A Docker container that contains WordPress + php-fpm (it must be installed and
configured) only, without nginx.
• A Docker container that contains MariaDB only, without nginx.
• A volume that contains your WordPress database.
• A second volume that contains your WordPress website files.
• You must use Docker named volumes for these two persistent storages. Bind
mounts are not allowed for these volumes.
• These named volumes must be configured so that their data ends up in /home/login/data
on the host machine. They remain Docker named volumes, not bind mounts. Re-
place "login" with your learner’s username.
• A docker-network that establishes the connection between your containers.
Your containers have to restart in case of a crash.
'
Quelques regles aussi :
'
A Docker container is not a virtual machine. Thus, it is not
recommended to use any hacky patches based on ’tail -f’ and similar
methods when trying to run it. Read about how daemons work and
whether it’s a good idea to use them or not.
Of course, using network: host or --link or links: is forbidden.
The network line must be present in your docker-compose.yml file.
Your containers must not be started with a command running an
infinite loop. Thus, this also applies to any command used as
entrypoint, or used in entrypoint scripts. The following are a
few prohibited hacky patches: tail -f, bash, sleep infinity, while
true.
Read about PID 1 and the best practices for writing Dockerfiles.
• In your WordPress database, there must be two users, one of them being the ad-
ministrator. The administrator’s username can’t contain admin/Admin or admin-
istrator/Administrator (e.g., admin, administrator, Administrator, admin-123, and
so forth).
Your volumes will be available in the /home/login/data folder of the
host machine using Docker. Of course, you have to replace the login
with yours.
To make things simpler, you have to configure your domain name so it points to your
local IP address.
This domain name must be login.42.fr. Again, you have to use your own login.
For example, if your login is wil, wil.42.fr will redirect to the IP address pointing to
wil’s website.
The latest tag is prohibited.
No password must be present in your Dockerfiles.
It is mandatory to use environment variables.
Also, it is mandatory to use a .env file to store environment
variables. It is strongly recommended that you use Docker secrets to
store any confidential information. Any credentials, API keys,
or passwords found in your Git repository (outside of properly
configured secrets) will result in project failure.
Your NGINX container must be the only entrypoint into your
infrastructure via the port 443 only, using the TLSv1.2 or TLSv1.3
protocol.
'

Ma structure de fichiers est la suivante :
'
inception
├── secrets
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
├── srcs
│   ├── requirements
│   │   ├── mariadb
│   │   │   ├── conf
│   │   │   │   └── server.cnf
│   │   │   ├── tools
│   │   │   │   └── entrypoint.sh
│   │   │   └── Dockerfile
│   │   ├── nginx
│   │   │   ├── conf
│   │   │   │   └── nginx.conf
│   │   │   ├── tools
│   │   │   │   └── entrypoint.sh
│   │   │   └── Dockerfile
│   │   └── wordpress
│   │       ├── conf
│   │       │   └── www.conf
│   │       ├── tools
│   │       │   └── entrypoint.sh
│   │       └── Dockerfile
│   ├── .env
│   └── docker-compose.yml
├── DEV_DOC.md
├── Makefile
├── README.md
└── USER_DOC.md
'

J'ai deja cree ma machine virtuelle, sous Debian bookworm, avec interface graphique (XFCE) et reliee a un VScode sur l'ordinateur hote en connexion ssh.

J'ai egalement ecrit les fichiers concernant nginx :
Dockerfile :
'
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx \
    openssl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /etc/nginx/ssl /var/www/html

RUN printf '%s\n' \
    '<!doctype html>' \
    '<html><body><h1>NGINX fonctionne !</h1></body></html>' \
    > /var/www/html/index.html

COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 443

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
'
nginx.conf :
'
user www-data;
worker_processes auto;
pid /run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type applications/octet-stream;

    access_log /dev/stdout;
    error_log /dev/stderr warn;

    server {
        listen 443 ssl;
        server_name lbonnet.42.fr;

        ssl_certificate /etc/nginx/ssl/server.crt;
        ssl_certificate_key /etc/nginx/ssl/server.key;

        ssl_protocols TLSv1.2 TLSv1.3;

        root /var/www/html;
        index index.php index.html;

        location / {
            try_files $uri $uri/ /index.php?$args;
        }

        location ~ \.php$ {
            try_files $uri =404;
            include fastcgi_params;
            fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
            fastcgi_pass wordpress:9000;
        }
    }
}
'
entrypoint.sh :
'
#!/bin/sh
set -eu

mkdir -p /etc/nginx/ssl

if [ ! -s /etc/nginx/ssl/server.crt ] || \
    [ ! -s /etc/nginx/ssl/server.key ]; then
    openssl req -x509 -nodes -days 365 \
        -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/server.key \
        -out /etc/nginx/ssl/server.crt \
        -subj "/CN=${DOMAIN_NAME:-localhost}" \
        -addext "subjectAltName=DNS:${DOMAIN_NAME:-localhost}"
fi

nginx -t
exec nginx -g "daemon off;"
'

Et les fichiers concernant MariaDB :
Dockerfile :
'
FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends mariadb-server
RUN rm -rf /var/lib/apt/lists/*

COPY conf/server.cnf /etc/mysql/mariadb.conf.d/99-server.cnf
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
'
server.cnf :
'
[mysqld]
bind-address = 0.0.0.0
port = 3306
datadir = /var/lib/mysql
'
entrypoint.sh :
'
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
'

Enfin, les fichiers concernant WordPress :
Dockerfile :
'
FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
  php8.2-fpm \
  php8.2-mysql \
  php8.2-curl \
  php8.2-gd \
  php8.2-intl \
  php8.2-mbstring \
  php8.2-xml \
  php8.2-zip \
  curl \
  ca-certificates \
  tar \
  && rm -rf /var/lib/apt/lists/*

RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
RUN chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp

RUN mkdir -p /var/www/html /run/php

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /var/www/html

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
'
www.conf :
'
[www]
user = www-data
group = www-data
listen = 9000
listen.owner = www-data
listen.group = www-data
pm = dynamic
pm.max_children = 5
pm.start_servers = 2
pm.min_spare_servers = 1
pm.max_spare_servers = 3
'
entrypoint.sh :
'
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
if [ ! -f "$WP_PATH/wp-includes/version.php"]; then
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
echo "Waiting for MariaDB"

READY=0
ATTEMPT=0

while [ "$ATTEMPT" -lt 30 ];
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

if [ "$READY" -ne 1]; then
    echo "MariaDB is not ready'." >&2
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
'

Le fichier docker-compose.yml est ecrit :
'
services:
  nginx:
    build:
      context: ./requirements/nginx
      dockerfile: Dockerfile
    image: nginx
    container_name: nginx
    restart: unless-stopped
    env_file:
      - .env
    ports:
      - "443:443"
    volumes:
      - wordpress_data:/var/www/html:ro
    depends_on:
      - wordpress
    networks:
      - inception

  wordpress:
    build:
      context: ./requirements/wordpress
      dockerfile: Dockerfile
    image: wordpress
    container_name: wordpress
    restart: unless-stopped
    env_file:
      - .env
    secrets:
      - db_password
      - wp_admin_password
      - wp_user_password
    volumes:
      - wordpress_data:/var/www/html
    depends_on:
      - mariadb
    networks:
      - inception

  mariadb:
    build:
      context: ./requirements/mariadb
      dockerfile: Dockerfile
    image: mariadb
    container_name: mariadb
    restart: unless-stopped
    env_file:
      - .env
    secrets:
      - db_password
      - db_root_password
    volumes:
      - mariadb_data:/var/lib/mysql
    networks:
      - inception

secrets:
  db_password:
    file: ../secrets/db_password.txt
  db_root_password:
    file: ../secrets/db_root_password.txt
  wp_admin_password:
    file: ../secrets/wp_admin_password.txt
  wp_user_password:
    file: ../secrets/wp_user_password.txt

volumes:
  wordpress_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /home/lbonnet/data/wordpress

  mariadb_data:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /home/lbonnet/data/mariadb

networks:
  inception:
    driver: bridge
'
Tout a ete teste. Chaque module a ete lance independamment des autres, puis tous ensemble. Le site est accessible via un navigateur ouvert sur la VM, la persistance des donnees est verifiee, le restart de la VM aussi. A priori, tout semble fonctionnel.

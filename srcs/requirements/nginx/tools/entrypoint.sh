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
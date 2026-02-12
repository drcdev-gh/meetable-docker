#!/bin/sh
set -e

echo "Generating .env file..."
envsubst < /var/www/meetable/.env.template > /var/www/meetable/.env

DB_FILE="/var/www/meetable/database/database.sqlite"
if [ ! -f $DB_FILE ]
then
    touch $DB_FILE
    cd /var/www/meetable/ && php82 artisan migrate --force
fi

exec "$@"


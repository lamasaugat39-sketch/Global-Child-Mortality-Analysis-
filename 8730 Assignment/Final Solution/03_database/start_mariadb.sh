#!/bin/bash
# Start MariaDB when systemd is not available (for example on some student lab images).
set -e
sudo mkdir -p /var/run/mysqld
sudo chown mysql:mysql /var/run/mysqld
if ! mariadb -u reit_user -pSmartCentres8730 -h 127.0.0.1 -e "SELECT 1" >/dev/null 2>&1; then
  sudo mariadbd-safe --datadir=/var/lib/mysql \
    --socket=/var/run/mysqld/mysqld.sock \
    --pid-file=/var/run/mysqld/mysqld.pid \
    --user=mysql >/tmp/mariadb-safe.log 2>&1 &
  sleep 3
fi
mariadb -u reit_user -pSmartCentres8730 -h 127.0.0.1 -e "SELECT VERSION();"

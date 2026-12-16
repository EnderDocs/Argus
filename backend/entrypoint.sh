#!/bin/sh
set -e

DB_HOST="${DB_HOST:-mariadb}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-argus_db}"
DB_USER="${DB_USER:-argus_user}"
DB_PASSWORD="${DB_PASSWORD:-argus_pass}"

echo "==> A aguardar MariaDB em ${DB_HOST}:${DB_PORT}..."
until mariadb --ssl=0 -h "${DB_HOST}" -P "${DB_PORT}" -u "${DB_USER}" "-p${DB_PASSWORD}" "${DB_NAME}" -e "SELECT 1;" >/dev/null 2>&1; do
  sleep 1
done
echo "[ok] MariaDB pronto."

TABLE_EXISTS=$(mariadb --ssl=0 -N -s -h "${DB_HOST}" -P "${DB_PORT}" -u "${DB_USER}" "-p${DB_PASSWORD}" "${DB_NAME}" \
  -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${DB_NAME}' AND table_name='users';")

if [ "${TABLE_EXISTS}" = "0" ]; then
  echo "==> Base de dados vazia: a carregar schema.sql, views.sql e seed.sql..."
  mariadb --ssl=0 -h "${DB_HOST}" -P "${DB_PORT}" -u "${DB_USER}" "-p${DB_PASSWORD}" "${DB_NAME}" < /db/schema.sql
  mariadb --ssl=0 -h "${DB_HOST}" -P "${DB_PORT}" -u "${DB_USER}" "-p${DB_PASSWORD}" "${DB_NAME}" < /db/views.sql
  mariadb --ssl=0 -h "${DB_HOST}" -P "${DB_PORT}" -u "${DB_USER}" "-p${DB_PASSWORD}" "${DB_NAME}" < /db/seed.sql
  echo "[ok] SQL inicial carregado."
fi

echo "==> A aplicar migrações Django e configuração inicial..."
python manage.py migrate --noinput
python manage.py setup_site
python manage.py ensure_seed_files
echo "[ok] Backend pronto."

exec "$@"

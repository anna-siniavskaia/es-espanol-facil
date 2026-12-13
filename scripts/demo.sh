#!/bin/sh
set -eu

docker compose up --detach --build

attempt=0
until curl -fsS "http://127.0.0.1:${APP_PORT:-8000}/" >/dev/null; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 30 ]; then
        docker compose logs --no-color
        exit 1
    fi
    sleep 2
done

docker compose exec -T db sh -c \
  'exec mysql -h 127.0.0.1 -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE" -e "SELECT 1 FROM users LIMIT 0; SELECT 1 FROM user_progress LIMIT 0"' \
  >/dev/null

printf '\nDemo is ready: http://127.0.0.1:%s\n' "${APP_PORT:-8000}"

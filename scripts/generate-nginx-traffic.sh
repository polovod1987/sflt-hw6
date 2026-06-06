#!/usr/bin/env bash
# Генерация нагрузки на nginx, чтобы в access.log появились записи
# для Logstash и Filebeat.
# Запуск:  bash scripts/generate-nginx-traffic.sh

set -euo pipefail
URL="${URL:-http://localhost:8080}"

for i in $(seq 1 30); do
    curl -s -o /dev/null -w "%{http_code} %{url_effective}\n" "$URL/"
    curl -s -o /dev/null -w "%{http_code} %{url_effective}\n" "$URL/about"
    curl -s -o /dev/null -w "%{http_code} %{url_effective}\n" "$URL/not-found-$i"
done

echo "Done. Проверьте логи: docker exec nginx tail /var/log/nginx/access.log"

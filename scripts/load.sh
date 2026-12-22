#!/usr/bin/env bash
# bash scripts/load.sh [интервал в секундах] [базовый URL API]
set -u

interval="${1:-1}"
base_url="${2:-http://localhost:8080}"

if [[ $# -gt 2 || ! "$interval" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
  echo "Использование: bash scripts/load.sh [интервал >= 0, например 0.2] [URL API]" >&2
  exit 1
fi

command -v curl >/dev/null || { echo "Нужен curl" >&2; exit 1; }
trap 'printf "\nНагрузка остановлена.\n"; exit 130' INT TERM

echo "POST ${base_url%/}/orders; пауза между запросами: ${interval} с. Остановка: Ctrl+C."

while true; do
  printf '[%s] ' "$(date '+%H:%M:%S')"
  # HTTP-ошибки и недоступность API не останавливают нагрузку.
  curl --silent --show-error --connect-timeout 2 --max-time 5 \
    --request POST "${base_url%/}/orders" \
    --header 'Content-Type: application/json' \
    --data '{"amount":1500.00,"items_count":3}' \
    --output /dev/null \
    --write-out 'HTTP %{http_code}, время %{time_total} с\n'
  sleep "$interval" || exit 1
done

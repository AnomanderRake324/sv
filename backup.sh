#!/bin/sh
# Резервное копирование PostgreSQL. Запускать из корня проекта:
#   ./backup.sh
#
# Для автоматизации добавьте в cron, например ежедневно в 03:00:
#   0 3 * * * cd /path/to/mining-supplier-ai-kz && ./backup.sh >> /var/log/msai-backup.log 2>&1
#
# Хранит последние KEEP_DAYS дней локально в ./backups. Для реальной защиты
# от потери данных дополнительно синхронизируйте ./backups во внешнее
# хранилище (объектное хранилище, отдельный сервер и т.п.) — локальные
# бэкапы на том же сервере не защищают от отказа самого сервера.

set -eu

KEEP_DAYS="${KEEP_DAYS:-14}"
BACKUP_DIR="$(cd "$(dirname "$0")" && pwd)/backups"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"

# Значения по умолчанию совпадают с .env.example — переопределите через .env при необходимости
POSTGRES_USER="${POSTGRES_USER:-msai}"
POSTGRES_DB="${POSTGRES_DB:-mining_supplier_db}"

mkdir -p "$BACKUP_DIR"

OUT_FILE="$BACKUP_DIR/backup_${TIMESTAMP}.sql"

echo "==> Создаю дамп ${POSTGRES_DB} в ${OUT_FILE}"
docker compose exec -T postgres pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" > "$OUT_FILE"

if [ ! -s "$OUT_FILE" ]; then
    echo "!! Дамп пустой или не создался — проверьте, что контейнер postgres запущен (docker compose ps)"
    rm -f "$OUT_FILE"
    exit 1
fi

gzip "$OUT_FILE"
echo "==> Готово: ${OUT_FILE}.gz"

echo "==> Удаляю бэкапы старше ${KEEP_DAYS} дней"
find "$BACKUP_DIR" -name "backup_*.sql.gz" -mtime "+${KEEP_DAYS}" -delete

echo "==> Текущие бэкапы:"
ls -lh "$BACKUP_DIR"

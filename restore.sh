#!/bin/sh
# Восстановление PostgreSQL из бэкапа, созданного backup.sh.
# Использование:
#   ./restore.sh backups/backup_20260731_030000.sql.gz
#
# ВНИМАНИЕ: перезаписывает текущую базу данных. Подтверждение запрашивается.

set -eu

if [ $# -ne 1 ]; then
    echo "Использование: ./restore.sh <путь-к-бэкапу.sql.gz>"
    exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "Файл не найден: $BACKUP_FILE"
    exit 1
fi

POSTGRES_USER="${POSTGRES_USER:-msai}"
POSTGRES_DB="${POSTGRES_DB:-mining_supplier_db}"

echo "!! Это ЗАМЕНИТ текущие данные в базе '${POSTGRES_DB}' содержимым файла:"
echo "   ${BACKUP_FILE}"
printf "Продолжить? [y/N] "
read -r CONFIRM
if [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
    echo "Отменено."
    exit 0
fi

echo "==> Восстанавливаю..."
gunzip -c "$BACKUP_FILE" | docker compose exec -T postgres psql -U "$POSTGRES_USER" "$POSTGRES_DB"
echo "==> Готово."

#!/bin/sh
set -e

i=0
until npx prisma migrate deploy; do
  i=$((i + 1))
  if [ "$i" -ge 30 ]; then
    echo "Prisma migrate failed after 30 attempts"
    exit 1
  fi
  echo "Database not ready, retrying ($i/30)..."
  sleep 2
done

exec node dist/main.js

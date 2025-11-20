#!/usr/bin/env bash
set -e

PORT=${PORT:-8000}

# Kill existing runserver if present
if lsof -i :$PORT >/dev/null 2>&1; then
    echo "Port $PORT in use, killing process..."
    fuser -k $PORT/tcp || true
fi

nohup python manage.py runserver 0.0.0.0:$PORT > /tmp/django_server.log 2>&1 &

# wait for server
for i in {1..15}; do
    sleep 1
    if curl -sS "http://127.0.0.1:$PORT/profile/1/" >/dev/null 2>&1; then
        echo "Server is up"
        exit 0
    fi
done

cat /tmp/django_server.log
exit 1

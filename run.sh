#!/bin/bash
# run.sh - Start Django development server in background

set -e

# Set default port to 8000 if not provided
export PORT=${PORT:-8000}

echo "=== Starting Django server on port $PORT ==="

# Kill any existing Django server on this port
echo "Checking for existing Django processes..."
pkill -f "manage.py runserver" || true
sleep 2

# Start Django server in background
echo "Starting Django server..."
nohup python manage.py runserver 0.0.0.0:$PORT > /tmp/django_server.log 2>&1 &

# Wait for server to become available
echo "Waiting for server to be ready..."
for i in {1..30}; do
    if curl -s http://localhost:$PORT/ > /dev/null 2>&1; then
        echo "Django server is running on port $PORT"
        exit 0
    fi
    sleep 1
done

echo "ERROR: Django server failed to start within 30 seconds"
echo "Server log:"
cat /tmp/django_server.log
exit 1

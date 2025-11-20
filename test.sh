#!/usr/bin/env bash
set -e

PORT=${PORT:-8000}

# Ensure server is running
bash ./run.sh

# Perform HTTP check
RESPONSE=$(curl -s -w "%{http_code}" http://127.0.0.1:$PORT/profile/1/)
BODY=${RESPONSE%???}
CODE=${RESPONSE: -3}

echo "Status: $CODE"
if [ "$CODE" != "200" ]; then
    echo "Request failed with code $CODE"
    echo "Body: $BODY"
    exit 2
fi

echo "Response body: $BODY"

echo "Test passed"

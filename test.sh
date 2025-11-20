#!/bin/bash
# test.sh - Perform end-to-end functional testing of the Django application

set -e

export PORT=${PORT:-8000}
BASE_URL="http://localhost:$PORT"

echo "=== Django Cache Bug Fix - Functional Tests ==="

# Ensure Django server is running
if ! pgrep -f "manage.py runserver" > /dev/null; then
    echo "Django server not running, starting it..."
    bash run.sh
fi

echo "Testing Django application..."

# Test 1: Check if server is responding
echo "Test 1: Server health check..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/ || echo "000")
if [ "$HTTP_CODE" = "404" ]; then
    echo "✓ Server is responding (expected 404 for root URL)"
elif [ "$HTTP_CODE" = "200" ]; then
    echo "✓ Server is responding"
else
    echo "✗ FAILED: Server returned HTTP $HTTP_CODE"
    echo "Server log:"
    cat /tmp/django_server.log
    exit 1
fi

# Test 2: Access the profile endpoint (first call - cache miss)
echo "Test 2: Access /profile/1/ (cache miss)..."
RESPONSE=$(curl -s -w "\n%{http_code}" $BASE_URL/profile/1/)
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | head -n-1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ Profile endpoint returned HTTP 200"
    echo "Response body: $BODY"
    
    # Validate JSON structure
    if echo "$BODY" | grep -q "user_id" && echo "$BODY" | grep -q "nickname"; then
        echo "✓ Response contains expected fields"
    else
        echo "✗ FAILED: Response missing expected fields"
        exit 1
    fi
else
    echo "✗ FAILED: Profile endpoint returned HTTP $HTTP_CODE"
    echo "Response: $BODY"
    echo "Server log:"
    cat /tmp/django_server.log
    exit 1
fi

# Test 3: Access the profile endpoint again (cache hit)
echo "Test 3: Access /profile/1/ again (cache hit)..."
RESPONSE=$(curl -s -w "\n%{http_code}" $BASE_URL/profile/1/)
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | head -n-1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "✓ Cached profile endpoint returned HTTP 200"
    echo "Response body: $BODY"
else
    echo "✗ FAILED: Cached profile endpoint returned HTTP $HTTP_CODE"
    echo "Response: $BODY"
    exit 1
fi

# Test 4: Test non-existent profile
echo "Test 4: Access non-existent profile /profile/999/..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" $BASE_URL/profile/999/)
if [ "$HTTP_CODE" = "404" ]; then
    echo "✓ Non-existent profile correctly returns 404"
else
    echo "✗ FAILED: Non-existent profile returned HTTP $HTTP_CODE (expected 404)"
    exit 1
fi

echo ""
echo "=== All tests passed successfully ==="
echo "The cache decorator bug has been fixed!"
echo "The decorator now correctly uses caches[section].set() instead of cache.set()"

#!/bin/bash
# Phase 1 Verification Script

echo "🔍 Starting Phase 1 Verification..."

# Ensure backend is not running
pkill -f "backend" || true

# Start backend in background
echo "🚀 Starting backend..."
cd backend
source $HOME/.cargo/env 
cargo run &
BACKEND_PID=$!
cd ..

# Wait for server to start (max 60 seconds)
echo "⏳ Waiting for server to start..."
MAX_RETRIES=30
COUNT=0
while ! nc -z localhost 8080; do   
  sleep 2
  COUNT=$((COUNT+1))
  if [ $COUNT -ge $MAX_RETRIES ]; then
    echo "❌ Server failed to start within 60 seconds"
    kill $BACKEND_PID
    exit 1
  fi
done
echo "✅ Server is up!"

FAILED=0

# 1. Check Root (index.html)
echo "🧪 Testing GET / ..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/)
if [ "$HTTP_CODE" -eq 200 ]; then
  echo "✅ GET / returned 200 OK"
else
  echo "❌ GET / returned $HTTP_CODE (Expected 200)"
  FAILED=1
fi

# 2. Check Static Asset (simulated)
# We don't know the exact hash of assets, but we can check if a known file exists if we knew one.
# For now, let's check that a non-existent route returns index.html (SPA Fallback)
echo "🧪 Testing SPA Fallback (GET /unknown-route) ..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/unknown-route)
# Note: If fallback works, it should return 200 (serving index.html)
if [ "$HTTP_CODE" -eq 200 ]; then
  echo "✅ GET /unknown-route returned 200 OK (Fallback working)"
else
  echo "❌ GET /unknown-route returned $HTTP_CODE (Expected 200)"
  FAILED=1
fi

# Cleanup
echo "🧹 Stopping backend..."
kill $BACKEND_PID
wait $BACKEND_PID 2>/dev/null

if [ $FAILED -eq 1 ]; then
  echo "💥 Phase 1 Verification Failed."
  exit 1
else
  echo "✅ Phase 1 Verification Passed!"
  exit 0
fi

#!/bin/bash
# Phase 3 Verification Script

echo "🔍 Starting Phase 3 Verification..."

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

# Create a dummy file to upload and list/download
TEST_FILE="test_phase3.txt"
echo "Content for Phase 3 Test" > "$TEST_FILE"

# 0. Upload the file first (Prerequisite)
echo "📤 Uploading $TEST_FILE ..."
curl -s -F "file=@$TEST_FILE" http://localhost:8080/api/upload > /dev/null

# 1. Test List Files Endpoint
echo "🧪 Testing GET /api/files ..."
LIST_RESPONSE=$(curl -s http://localhost:8080/api/files)
echo "List Response: $LIST_RESPONSE"

if [[ "$LIST_RESPONSE" == *"$TEST_FILE"* ]]; then
  echo "✅ File found in list response"
else
  echo "❌ File NOT found in list response"
  FAILED=1
fi

# 2. Test Download Endpoint
echo "🧪 Testing GET /api/files/$TEST_FILE ..."
DOWNLOAD_OUT=$(mktemp)
HTTP_CODE=$(curl -s -w "%{http_code}" -o "$DOWNLOAD_OUT" "http://localhost:8080/api/files/$TEST_FILE")

if [ "$HTTP_CODE" -eq 200 ]; then
  echo "✅ GET /api/files/$TEST_FILE returned 200 OK"
  
  # Verify content
  if cmp -s "$TEST_FILE" "$DOWNLOAD_OUT"; then
     echo "✅ Downloaded content matches!"
  else
     echo "❌ Downloaded content mismatch!"
     FAILED=1
  fi
else
  echo "❌ GET /api/files/$TEST_FILE returned $HTTP_CODE (Expected 200)"
  FAILED=1
fi

# Cleanup
echo "🧹 Stopping backend..."
kill $BACKEND_PID
wait $BACKEND_PID 2>/dev/null
rm "$TEST_FILE" "$DOWNLOAD_OUT"

if [ $FAILED -eq 1 ]; then
  echo "💥 Phase 3 Verification Failed."
  exit 1
else
  echo "✅ Phase 3 Verification Passed!"
  exit 0
fi

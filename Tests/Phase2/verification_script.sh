#!/bin/bash
# Phase 2 Verification Script

echo "🔍 Starting Phase 2 Verification..."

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

# Create a dummy file to upload
echo "This is a test file for upload verification." > test_upload.txt

# 1. Test Upload Endpoint
# 1. Test Upload Endpoint
echo "🧪 Testing POST /api/upload ..."
# Use a temporary file for response to avoid head/tail issues
CURL_OUT=$(mktemp)
HTTP_CODE=$(curl -s -w "%{http_code}" -o "$CURL_OUT" -F "file=@test_upload.txt" http://localhost:8080/api/upload)
BODY=$(cat "$CURL_OUT")
rm "$CURL_OUT"

if [ "$HTTP_CODE" -eq 200 ]; then
  echo "✅ POST /api/upload returned 200 OK"
  echo "Response Body: $BODY"
  
  # Check if file exists in uploads directory
  # The filename should be test_upload.txt (sanitized)
  UPLOADED_FILE="backend/uploads/test_upload.txt"
  
  if [ -f "$UPLOADED_FILE" ]; then
     echo "✅ File found: $UPLOADED_FILE"
     
     # Verify content
     if cmp -s "test_upload.txt" "$UPLOADED_FILE"; then
        echo "✅ File content matches!"
     else
        echo "❌ File content mismatch!"
        FAILED=1
     fi
  else
     echo "❌ File not found: $UPLOADED_FILE"
     # List directory to see what's there
     ls -R backend/uploads
     FAILED=1
  fi
else
  echo "❌ POST /api/upload returned $HTTP_CODE (Expected 200)"
  echo "Response Body: $BODY"
  FAILED=1
fi

# Cleanup
echo "🧹 Stopping backend..."
kill $BACKEND_PID
wait $BACKEND_PID 2>/dev/null
rm test_upload.txt

if [ $FAILED -eq 1 ]; then
  echo "💥 Phase 2 Verification Failed."
  exit 1
else
  echo "✅ Phase 2 Verification Passed!"
  exit 0
fi

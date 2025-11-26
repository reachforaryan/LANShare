#!/bin/bash
# Phase 4 Verification Script

echo "🔍 Starting Phase 4 Verification..."

# Install ws dependency for test script if missing
if [ ! -d "Tests/Phase4/node_modules" ]; then
    echo "📦 Installing ws dependency..."
    cd Tests/Phase4
    npm init -y > /dev/null
    npm install ws > /dev/null
    cd ../..
fi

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

# Start WebSocket Listener in background
echo "🎧 Starting WebSocket listener..."
node Tests/Phase4/test_ws.js &
WS_PID=$!

# Give WS client a moment to connect
sleep 2

# Upload a file to trigger the event
TEST_FILE="test_phase4.txt"
echo "Content for Phase 4 Test" > "$TEST_FILE"
echo "📤 Uploading $TEST_FILE to trigger event..."
curl -s -F "file=@$TEST_FILE" http://localhost:8080/api/upload > /dev/null

# Wait for WS listener to finish
wait $WS_PID
WS_EXIT_CODE=$?

if [ $WS_EXIT_CODE -eq 0 ]; then
  echo "✅ WebSocket test passed!"
else
  echo "❌ WebSocket test failed (Exit code: $WS_EXIT_CODE)"
  FAILED=1
fi

# Cleanup
echo "🧹 Stopping backend..."
kill $BACKEND_PID
wait $BACKEND_PID 2>/dev/null
rm "$TEST_FILE"

if [ $FAILED -eq 1 ]; then
  echo "💥 Phase 4 Verification Failed."
  exit 1
else
  echo "✅ Phase 4 Verification Passed!"
  exit 0
fi

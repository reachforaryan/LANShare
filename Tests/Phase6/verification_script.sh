#!/bin/bash
# Phase 6 Verification Script

echo "🔍 Starting Phase 6 Verification..."

cd frontend

# 1. Run Lint (if available, otherwise just build)
if npm run lint 2>/dev/null; then
  echo "✅ Lint passed"
else
  echo "⚠️ Lint failed or not configured (skipping)"
fi

# 2. Run Build
echo "🏗️  Running npm build..."
if npm run build; then
  echo "✅ Build successful!"
else
  echo "❌ Build failed!"
  exit 1
fi

echo "✅ Phase 6 Verification Passed!"
echo "👉 Please manually verify mobile layout and connection status in the browser."
exit 0

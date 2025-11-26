#!/bin/bash
# Phase 5 Verification Script

echo "🔍 Starting Phase 5 Verification..."

cd frontend

# 1. Check if key components exist
echo "📂 Checking for component files..."
REQUIRED_FILES=(
  "src/components/FileUpload.tsx"
  "src/components/FileList.tsx"
  "src/hooks/useWebSocket.ts"
)

MISSING_FILES=0
for file in "${REQUIRED_FILES[@]}"; do
  if [ ! -f "$file" ]; then
    echo "❌ Missing file: $file"
    MISSING_FILES=1
  else
    echo "✅ Found: $file"
  fi
done

if [ $MISSING_FILES -eq 1 ]; then
  echo "💥 Verification Failed: Missing components."
  exit 1
fi

# 2. Run Build
echo "🏗️  Running npm build..."
if npm run build; then
  echo "✅ Build successful!"
else
  echo "❌ Build failed!"
  exit 1
fi

# 3. Check for index.html in dist
if [ -f "dist/index.html" ]; then
  echo "✅ dist/index.html generated"
else
  echo "❌ dist/index.html missing"
  exit 1
fi

echo "✅ Phase 5 Verification Passed!"
exit 0

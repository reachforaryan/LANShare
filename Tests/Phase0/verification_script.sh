#!/bin/bash
# Phase 0 Verification Script

echo "🔍 Starting Phase 0 Verification..."
FAILED=0

# 1. Check Directory Structure
if [ ! -d "backend" ]; then
  echo "❌ 'backend' directory missing"
  FAILED=1
else
  if [ ! -f "backend/Cargo.toml" ]; then
    echo "❌ 'backend/Cargo.toml' missing"
    FAILED=1
  fi
fi

if [ ! -d "frontend" ]; then 
  echo "❌ 'frontend' directory missing"
  FAILED=1
else
  if [ ! -f "frontend/package.json" ]; then
    echo "❌ 'frontend/package.json' missing"
    FAILED=1
  fi
fi

if [ ! -f "build.sh" ]; then
  echo "❌ 'build.sh' missing"
  FAILED=1
fi

# Stop here if structure is missing
if [ $FAILED -eq 1 ]; then
  echo "💥 Structure verification failed."
  exit 1
fi

# 2. Verify Build Script Execution
echo "🏗️  Running build.sh..."
chmod +x build.sh
./build.sh
if [ $? -ne 0 ]; then
    echo "❌ build.sh failed"
    exit 1
fi

# 3. Verify Backend Static Files
if [ ! -d "backend/dist" ]; then
  echo "❌ 'backend/dist' directory missing (should be created by build.sh)"
  exit 1
fi

if [ ! -f "backend/dist/index.html" ]; then
  echo "❌ 'backend/dist/index.html' missing"
  exit 1
fi

# 4. Verify Backend Compilation
echo "🦀 Checking Backend..."
cd backend
cargo check
if [ $? -ne 0 ]; then
  echo "❌ 'cargo check' failed"
  exit 1
fi
cd ..

echo "✅ Phase 0 Verification Passed!"
exit 0

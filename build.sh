#!/bin/bash
set -e

echo "Building Frontend..."
cd frontend
# Only install if node_modules doesn't exist to save time, or just always install?
# For now, let's assume we need to install.
npm install
npm run build
cd ..

echo "Copying to Backend..."
rm -rf backend/dist
mkdir -p backend/dist
cp -r frontend/dist/* backend/dist/

echo "Build Complete!"

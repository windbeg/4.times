#!/bin/bash

set -e

echo "🔨 Building TimeTracker (Release)..."

swift build -c release --disable-sandbox

echo "📦 Creating .app bundle..."
rm -rf TimeTracker.app
mkdir -p TimeTracker.app/Contents/MacOS
mkdir -p TimeTracker.app/Contents/Resources

echo "📋 Copying executable..."
cp .build/release/TimeTracker TimeTracker.app/Contents/MacOS/

echo "📋 Copying Info.plist..."
cp Resources/Info.plist TimeTracker.app/Contents/

echo "📋 Copying app icon..."
cp Resources/AppIcon.icns TimeTracker.app/Contents/Resources/

echo "✍️  Code signing..."
codesign --force --deep --sign - TimeTracker.app

echo "✅ Build complete: TimeTracker.app"
ls -lh TimeTracker.app

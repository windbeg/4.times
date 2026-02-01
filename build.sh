#!/bin/bash

set -e

echo "🔨 Building TimeTracker..."

swift build

echo "📦 Creating .app bundle..."
rm -rf TimeTracker.app
mkdir -p TimeTracker.app/Contents/MacOS
mkdir -p TimeTracker.app/Contents/Resources

echo "📋 Copying executable..."
cp .build/debug/TimeTracker TimeTracker.app/Contents/MacOS/

echo "📋 Copying Info.plist..."
cp Resources/Info.plist TimeTracker.app/Contents/

echo "✍️  Code signing..."
codesign --force --deep --sign - TimeTracker.app

echo "✅ Build complete: TimeTracker.app"

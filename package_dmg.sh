#!/bin/bash
set -e

APP_NAME="TimeTracker"
VERSION="1.0.2"
DMG_NAME="${APP_NAME}_v${VERSION}.dmg"
VOL_NAME="${APP_NAME}"
STAGING_DIR="./dmg_staging"

echo "💿 Preparing to package ${APP_NAME} v${VERSION} into DMG..."

# 1. Clean up previous builds
rm -rf "${STAGING_DIR}" "${DMG_NAME}"

# 2. Create staging directory
mkdir -p "${STAGING_DIR}"

# 3. Copy the .app bundle
if [ ! -d "${APP_NAME}.app" ]; then
    echo "❌ Error: ${APP_NAME}.app not found. Please build the app first."
    exit 1
fi

echo "📋 Copying app to staging area..."
cp -r "${APP_NAME}.app" "${STAGING_DIR}/"

# 4. Create symbolic link to Applications folder
echo "🔗 Creating /Applications link..."
ln -s /Applications "${STAGING_DIR}/Applications"

# 5. Create the DMG using hdiutil
echo "📦 Generating DMG..."
hdiutil create -volname "${VOL_NAME}" \
    -srcfolder "${STAGING_DIR}" \
    -ov -format UDZO \
    "${DMG_NAME}"

# 6. Cleanup
echo "🧹 Cleaning up..."
rm -rf "${STAGING_DIR}"

echo "✅ DMG Package Created Successfully: ${DMG_NAME}"

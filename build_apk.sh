#!/bin/bash

# MEFS Flutter APK Build Script
# This script builds a signed release APK for the MEFS application

set -e

echo "=========================================="
echo "MEFS Flutter APK Build Script"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed or not in PATH"
    exit 1
fi

# Get Flutter version
FLUTTER_VERSION=$(flutter --version | head -n 1)
print_info "Using: $FLUTTER_VERSION"

# Clean previous builds
print_info "Cleaning previous builds..."
flutter clean

# Get dependencies
print_info "Getting dependencies..."
flutter pub get

# Create keystore directory if it doesn't exist
KEYSTORE_DIR="android/app/keystore"
KEYSTORE_FILE="$KEYSTORE_DIR/release.keystore"
KEY_ALIAS="mefs_release"
STORE_PASSWORD="mefs123456"
KEY_PASSWORD="mefs123456"

if [ ! -d "$KEYSTORE_DIR" ]; then
    print_info "Creating keystore directory..."
    mkdir -p "$KEYSTORE_DIR"
fi

# Generate keystore if it doesn't exist
if [ ! -f "$KEYSTORE_FILE" ]; then
    print_info "Generating release keystore..."
    keytool -genkey -v \
        -keystore "$KEYSTORE_FILE" \
        -alias "$KEY_ALIAS" \
        -keyalg RSA \
        -keysize 2048 \
        -validity 10000 \
        -storepass "$STORE_PASSWORD" \
        -keypass "$KEY_PASSWORD" \
        -dname "CN=MEFS, OU=Development, O=MEFS, L=City, ST=State, C=US"
    print_info "Keystore created at: $KEYSTORE_FILE"
else
    print_info "Using existing keystore: $KEYSTORE_FILE"
fi

# Create key.properties file
print_info "Creating key.properties..."
cat > android/key.properties << EOF
storePassword=$STORE_PASSWORD
keyPassword=$KEY_PASSWORD
keyAlias=$KEY_ALIAS
storeFile=keystore/release.keystore
EOF

# Analyze code
print_info "Analyzing code..."
flutter analyze

# Run tests (if any)
print_info "Running tests..."
flutter test || print_warning "Some tests failed, continuing with build..."

# Build release APK
print_info "Building release APK..."
flutter build apk --release

# Get version from pubspec.yaml
VERSION=$(grep 'version:' pubspec.yaml | head -n 1 | awk '{print $2}')
BUILD_NAME=$(echo $VERSION | cut -d'+' -f1)
BUILD_NUMBER=$(echo $VERSION | cut -d'+' -f2)

# Rename APK with version
APK_SOURCE="build/app/outputs/flutter-apk/app-release.apk"
APK_DEST="build/app/outputs/flutter-apk/MEFS-v${BUILD_NAME}+${BUILD_NUMBER}.apk"

cp "$APK_SOURCE" "$APK_DEST"

# Build App Bundle for Play Store
print_info "Building App Bundle..."
flutter build appbundle --release

# Print results
print_info "=========================================="
print_info "Build completed successfully!"
print_info "=========================================="
print_info "APK Location: $APK_DEST"
print_info "APK Size: $(du -h $APK_DEST | cut -f1)"
print_info ""
print_info "App Bundle Location: build/app/outputs/bundle/release/app-release.aab"
print_info "App Bundle Size: $(du -h build/app/outputs/bundle/release/app-release.aab | cut -f1)"
print_info "=========================================="
print_info "Keystore Info:"
print_info "  Location: $KEYSTORE_FILE"
print_info "  Alias: $KEY_ALIAS"
print_info "  Password: $STORE_PASSWORD"
print_info "=========================================="
print_info "To install on device:"
print_info "  adb install $APK_DEST"
print_info "=========================================="

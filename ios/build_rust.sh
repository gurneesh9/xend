#!/bin/sh
# Builds the Rust library for the current Xcode target and copies it into the
# Frameworks/ directory so Xcode can embed and sign it.
set -e

# Resolve Rust target from Xcode environment variables.
if [ "$PLATFORM_NAME" = "iphonesimulator" ]; then
    if [ "$(uname -m)" = "arm64" ]; then
        RUST_TARGET="aarch64-apple-ios-sim"
    else
        RUST_TARGET="x86_64-apple-ios"
    fi
else
    RUST_TARGET="aarch64-apple-ios"
fi

# Find cargo — prefer the rustup-managed one for cross-compilation support.
export PATH="/opt/homebrew/opt/rustup/bin:/opt/homebrew/bin:$PATH"

# SRCROOT = …/p2pshare-UI/ios/
# Cargo workspace root is two levels up: …/file-sharing/
WORKSPACE_DIR="$(cd "$SRCROOT/../.." && pwd)"
cd "$WORKSPACE_DIR"

echo "Building xend-core for $RUST_TARGET..."
cargo build --target "$RUST_TARGET" --release -p xend-core

# Create/update the framework binary.
FRAMEWORK_DIR="$SRCROOT/Frameworks/xend_core.framework"
mkdir -p "$FRAMEWORK_DIR"

DYLIB="$WORKSPACE_DIR/target/$RUST_TARGET/release/libxend_core.dylib"
DEST="$FRAMEWORK_DIR/xend_core"

cp "$DYLIB" "$DEST"
# Set the install name so the OS can find it via @rpath at runtime.
install_name_tool -id "@rpath/xend_core.framework/xend_core" "$DEST"

# iOS requires every framework to have an Info.plist.
cat > "$FRAMEWORK_DIR/Info.plist" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>xend_core</string>
    <key>CFBundleIdentifier</key>
    <string>com.xend.xend-core</string>
    <key>CFBundleName</key>
    <string>xend_core</string>
    <key>CFBundlePackageType</key>
    <string>FMWK</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>MinimumOSVersion</key>
    <string>13.0</string>
    <key>CFBundleSupportedPlatforms</key>
    <array>
        <string>iPhoneOS</string>
    </array>
    <key>NSPrincipalClass</key>
    <string></string>
</dict>
</plist>
PLIST

echo "Framework ready at $FRAMEWORK_DIR"

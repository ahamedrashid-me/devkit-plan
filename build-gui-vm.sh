#!/bin/bash
# Build DevKit GUI VM as standalone executable
# Creates a portable binary that doesn't require Python

set -e

echo "═══════════════════════════════════════════════"
echo "Building DevKit GUI VM Executable"
echo "═══════════════════════════════════════════════"
echo ""

# Check if PyInstaller is installed
if ! command -v pyinstaller &> /dev/null; then
    echo "📦 Installing PyInstaller..."
    pip3 install pyinstaller -q
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/build/gui-vm"
DIST_DIR="$SCRIPT_DIR/dist"

echo "📂 Setting up build directories..."
mkdir -p "$BUILD_DIR"
mkdir -p "$DIST_DIR"

echo "🔨 Building executable from devkit-gui-vm.py..."
pyinstaller \
    --onefile \
    --windowed \
    --name devkit-vm \
    --distpath "$DIST_DIR" \
    --buildpath "$BUILD_DIR/build" \
    --specpath "$BUILD_DIR" \
    --icon=None \
    --add-data "$SCRIPT_DIR:." \
    "$SCRIPT_DIR/devkit-gui-vm.py" > /dev/null 2>&1

if [ $? -eq 0 ]; then
    EXECUTABLE="$DIST_DIR/devkit-vm"
    
    # Make it executable
    chmod +x "$EXECUTABLE"
    
    # Create a symlink for easy access
    ln -sf "$EXECUTABLE" "$SCRIPT_DIR/devkit-vm" 2>/dev/null || true
    
    echo ""
    echo "✅ Build successful!"
    echo ""
    echo "📍 Executable location:"
    echo "   $EXECUTABLE"
    echo ""
    echo "📍 Quick access:"
    echo "   $SCRIPT_DIR/devkit-vm"
    echo ""
    echo "🚀 To launch:"
    echo "   ./devkit-vm"
    echo "   or"
    echo "   $EXECUTABLE"
    echo ""
    echo "📦 Size: $(du -h "$EXECUTABLE" | cut -f1)"
else
    echo "❌ Build failed!"
    exit 1
fi

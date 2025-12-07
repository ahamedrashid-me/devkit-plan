#!/bin/bash
# DevKit Build Script

set -e

PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$PROJECT_DIR"

echo "Building ${PROJECT_NAME:-$(basename $PROJECT_DIR)}..."

# Build D project
dub build -c release

echo "Build complete!"

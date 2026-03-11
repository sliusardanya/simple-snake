#!/bin/bash
# Simple build script using docker-compose
# Builds all architectures in parallel

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/build"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}Building Snake for all architectures using Docker...${NC}"
echo ""

# Create build directory
mkdir -p "$BUILD_DIR"

# Build all architectures using docker-compose
echo -e "${YELLOW}Starting builds...${NC}"
docker-compose up --build

echo ""
echo -e "${GREEN}Build complete! Binaries are in: $BUILD_DIR/${NC}"
echo ""

if [ -d "$BUILD_DIR" ] && [ "$(ls -A $BUILD_DIR 2>/dev/null)" ]; then
    echo "Built binaries:"
    ls -lh "$BUILD_DIR"/
    echo ""
    echo "File types:"
    file "$BUILD_DIR"/* 2>/dev/null || true
else
    echo "No binaries found. Check for errors above."
fi

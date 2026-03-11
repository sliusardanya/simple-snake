#!/bin/bash
# Cross-compilation build script using Docker
# This script uses dockcross images for easy cross-compilation

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR/build"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

mkdir -p "$BUILD_DIR"

echo -e "${GREEN}Simple Snake - Docker Cross-Compilation Build Script${NC}"
echo "======================================================="
echo ""

# Function to build using dockcross
build_with_dockcross() {
    local image=$1
    local output=$2
    local extra_flags=$3

    echo -e "${YELLOW}Building for $output...${NC}"

    if ! docker pull "dockcross/$image" 2>/dev/null; then
        echo -e "${RED}Failed to pull dockcross/$image${NC}"
        return 1
    fi

    docker run --rm \
        -v "$SCRIPT_DIR:/work" \
        "dockcross/$image" \
        bash -c "gcc -Wall -Wextra -O2 -std=c99 -static $extra_flags -o /work/build/$output /work/snake.c"

    if [ -f "$BUILD_DIR/$output" ]; then
        echo -e "${GREEN}✓ Built: $output ($(du -h "$BUILD_DIR/$output" | cut -f1))${NC}"
        file "$BUILD_DIR/$output"
        echo ""
    else
        echo -e "${RED}✗ Failed to build: $output${NC}"
        echo ""
    fi
}

# Function to build using custom Alpine-based container
build_with_alpine() {
    local arch=$1
    local output=$2

    echo -e "${YELLOW}Building for $output using Alpine...${NC}"

    docker run --rm \
        -v "$SCRIPT_DIR:/work" \
        -w /work \
        "$arch/alpine:latest" \
        sh -c "apk add --no-cache gcc musl-dev && gcc -Wall -Wextra -O2 -std=c99 -static -o /work/build/$output /work/snake.c"

    if [ -f "$BUILD_DIR/$output" ]; then
        echo -e "${GREEN}✓ Built: $output ($(du -h "$BUILD_DIR/$output" | cut -f1))${NC}"
        file "$BUILD_DIR/$output"
        echo ""
    else
        echo -e "${RED}✗ Failed to build: $output${NC}"
        echo ""
    fi
}

# Parse command line arguments
if [ $# -eq 0 ]; then
    BUILD_ALL=true
else
    BUILD_ALL=false
    TARGETS=("$@")
fi

# Build targets
if [ "$BUILD_ALL" = true ] || [[ " ${TARGETS[@]} " =~ " mips " ]] || [[ " ${TARGETS[@]} " =~ " all " ]]; then
    build_with_dockcross "linux-mips" "snake-mips" ""
fi

if [ "$BUILD_ALL" = true ] || [[ " ${TARGETS[@]} " =~ " mipsel " ]] || [[ " ${TARGETS[@]} " =~ " all " ]]; then
    build_with_dockcross "linux-mipsel" "snake-mipsel" ""
fi

if [ "$BUILD_ALL" = true ] || [[ " ${TARGETS[@]} " =~ " armv7 " ]] || [[ " ${TARGETS[@]} " =~ " all " ]]; then
    build_with_dockcross "linux-armv7" "snake-armv7" ""
fi

if [ "$BUILD_ALL" = true ] || [[ " ${TARGETS[@]} " =~ " armv7l " ]] || [[ " ${TARGETS[@]} " =~ " all " ]]; then
    build_with_dockcross "linux-armv7l-musl" "snake-armv7l" ""
fi

if [ "$BUILD_ALL" = true ] || [[ " ${TARGETS[@]} " =~ " armv8 " ]] || [[ " ${TARGETS[@]} " =~ " arm64 " ]] || [[ " ${TARGETS[@]} " =~ " all " ]]; then
    build_with_dockcross "linux-arm64" "snake-arm64" ""
fi

if [ "$BUILD_ALL" = true ] || [[ " ${TARGETS[@]} " =~ " x86_64 " ]] || [[ " ${TARGETS[@]} " =~ " all " ]]; then
    build_with_alpine "amd64" "snake-x86_64"
fi

if [ "$BUILD_ALL" = true ] || [[ " ${TARGETS[@]} " =~ " i386 " ]] || [[ " ${TARGETS[@]} " =~ " x86 " ]] || [[ " ${TARGETS[@]} " =~ " all " ]]; then
    build_with_alpine "i386" "snake-i386"
fi

echo ""
echo -e "${GREEN}Build complete! Binaries are in: $BUILD_DIR/${NC}"
echo ""
echo "Built binaries:"
ls -lh "$BUILD_DIR"/ 2>/dev/null || echo "No binaries found"

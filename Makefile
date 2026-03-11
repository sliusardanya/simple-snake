# Simple Snake Game Makefile
# Supports multiple architectures and static compilation

CC = gcc
CFLAGS = -Wall -Wextra -O2 -std=c99
LDFLAGS = -static
TARGET = snake
BUILD_DIR = build

# Source files
SRC = snake.c

# Default target
all: $(TARGET)

# Build for current architecture
$(TARGET): $(SRC)
	$(CC) $(CFLAGS) -o $(TARGET) $(SRC)

# Static build for current architecture
static: $(SRC)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $(TARGET) $(SRC)

# Docker-based cross-compilation targets
docker-all:
	@echo "Building all architectures using Docker..."
	@./build-docker.sh

docker-mips:
	@./build-docker.sh mips

docker-mipsel:
	@./build-docker.sh mipsel

docker-armv7:
	@./build-docker.sh armv7

docker-armv8:
	@./build-docker.sh arm64

docker-x86_64:
	@./build-docker.sh x86_64

docker-i386:
	@./build-docker.sh i386

# Cross-compilation targets for OpenWRT and other platforms

# MIPS (big endian) - common on older OpenWRT routers
mips:
	mips-linux-gnu-gcc $(CFLAGS) $(LDFLAGS) -o $(TARGET)-mips $(SRC)

# MIPS (little endian) - common on newer OpenWRT routers
mipsel:
	mipsel-linux-gnu-gcc $(CFLAGS) $(LDFLAGS) -o $(TARGET)-mipsel $(SRC)

# ARMv7 - 32-bit ARM
armv7:
	arm-linux-gnueabihf-gcc $(CFLAGS) $(LDFLAGS) -march=armv7-a -o $(TARGET)-armv7 $(SRC)

# ARMv8/ARM64 - 64-bit ARM
armv8:
	aarch64-linux-gnu-gcc $(CFLAGS) $(LDFLAGS) -o $(TARGET)-armv8 $(SRC)

# x86_64 static build
x86_64:
	gcc $(CFLAGS) $(LDFLAGS) -m64 -o $(TARGET)-x86_64 $(SRC)

# i386 static build
i386:
	gcc $(CFLAGS) $(LDFLAGS) -m32 -o $(TARGET)-i386 $(SRC)

# macOS universal binary (if running on macOS)
macos-universal:
	clang $(CFLAGS) -arch x86_64 -arch arm64 -o $(TARGET)-macos $(SRC)

# Build all cross-compiled versions (requires cross-compilation toolchains)
all-arch: mips mipsel armv7 armv8 x86_64

# Clean build artifacts
clean:
	rm -f $(TARGET) $(TARGET)-* *.o
	rm -rf $(BUILD_DIR)

# Install to system (requires sudo)
install: $(TARGET)
	install -m 755 $(TARGET) /usr/local/bin/

# Uninstall from system (requires sudo)
uninstall:
	rm -f /usr/local/bin/$(TARGET)

.PHONY: all static clean install uninstall mips mipsel armv7 armv8 x86_64 i386 macos-universal all-arch \
        docker-all docker-mips docker-mipsel docker-armv7 docker-armv8 docker-x86_64 docker-i386

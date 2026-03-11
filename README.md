# Simple Snake Game for Terminal

A zero-dependency snake game written in C for terminal/console. Designed to run on OpenWRT routers (MIPS, ARM) as well as standard Linux and macOS systems.

## Features

- Zero external dependencies (only uses standard C library and POSIX APIs)
- Portable across architectures (MIPS, ARMv7, ARMv8, x86, x86_64, ARM64)
- Static compilation support for embedded systems
- ANSI terminal control (works on any POSIX-compliant terminal)
- Small binary size
- Low resource usage

## Controls

- **Arrow Keys** or **WASD**: Move the snake
- **Q**: Quit the game

## Compilation

### Quick Start (Current System)

```bash
# Dynamic build
make

# Static build (recommended for OpenWRT)
make static

# Run the game
./snake
```

### Cross-Compilation Using Docker (Recommended)

The easiest way to build for all architectures without installing toolchains:

```bash
# Build for all architectures (recommended)
make docker-all
# or use the script directly
./build-docker.sh

# Build for specific architecture
make docker-mips      # MIPS big endian
make docker-mipsel    # MIPS little endian
make docker-armv7     # ARMv7 32-bit
make docker-armv8     # ARMv8/ARM64 64-bit
make docker-x86_64    # x86_64
make docker-i386      # i386 32-bit

# Using docker-compose (parallel builds)
docker-compose up

# Binaries will be in the build/ directory
```

**Requirements:** Docker installed and running

### Cross-Compilation for OpenWRT/Embedded Devices (Native Toolchains)

If you prefer to install toolchains locally instead of using Docker:

```bash
# For MIPS-based routers (big endian)
make mips

# For MIPS-based routers (little endian)
make mipsel

# For ARMv7 devices (32-bit ARM)
make armv7

# For ARMv8/ARM64 devices (64-bit ARM)
make armv8

# Build all architectures
make all-arch
```

### macOS Universal Binary

```bash
make macos-universal
```

### Manual Compilation

If you don't have `make` available:

```bash
# Dynamic compilation
gcc -Wall -Wextra -O2 -std=c99 -o snake snake.c

# Static compilation
gcc -Wall -Wextra -O2 -std=c99 -static -o snake snake.c
```

## Installing Cross-Compilation Toolchains

### Ubuntu/Debian

```bash
sudo apt-get install gcc-mips-linux-gnu gcc-mipsel-linux-gnu \
                     gcc-arm-linux-gnueabihf gcc-aarch64-linux-gnu
```

### macOS (using Homebrew)

```bash
# For ARM cross-compilation
brew install arm-linux-gnueabihf-binutils
brew install aarch64-elf-gcc

# Or use the OpenWRT SDK
```

### Docker Images Used

The Docker-based build system uses:
- **dockcross** images: Pre-configured cross-compilation environments
  - `dockcross/linux-mips` - MIPS big endian
  - `dockcross/linux-mipsel` - MIPS little endian
  - `dockcross/linux-armv7` - ARMv7 32-bit
  - `dockcross/linux-arm64` - ARM64/ARMv8
- **Alpine Linux** images: Lightweight musl-based builds
  - `amd64/alpine` - x86_64
  - `i386/alpine` - i386 32-bit

### Using OpenWRT SDK

For best compatibility with OpenWRT devices, you can also use the OpenWRT SDK:

1. Download the SDK from https://downloads.openwrt.org/
2. Extract and set up the SDK
3. Compile using the SDK's toolchain

However, the Docker method is simpler and more portable.

## Deployment to OpenWRT Devices

1. Compile statically for your device's architecture
2. Transfer to the device:
   ```bash
   scp snake-mipsel root@192.168.1.1:/tmp/
   ```
3. SSH into the device and run:
   ```bash
   ssh root@192.168.1.1
   chmod +x /tmp/snake-mipsel
   /tmp/snake-mipsel
   ```

## Technical Details

- **Language**: C99
- **Dependencies**: None (uses only libc and POSIX APIs)
- **Terminal Control**: ANSI escape sequences + termios
- **Input Handling**: Non-blocking input with select()
- **Portability**: Tested on Linux, macOS, and OpenWRT

## Architecture Support

- ✅ x86_64 (Linux, macOS)
- ✅ i386/x86 (Linux)
- ✅ ARM64/AArch64 (macOS M1/M2, Linux)
- ✅ ARMv7 (Raspberry Pi, OpenWRT)
- ✅ MIPS (OpenWRT routers)
- ✅ MIPSEL (OpenWRT routers)

## Troubleshooting

### Static compilation fails
Some systems don't have static libc installed. Install it:
```bash
# Ubuntu/Debian
sudo apt-get install libc6-dev-i386  # for 32-bit
```

### Terminal display issues
Ensure your terminal supports ANSI escape codes. Most modern terminals do (xterm, Terminal.app, iTerm2, etc.).

### Game runs too fast/slow
Adjust the `usleep(100000)` value in snake.c (line represents microseconds, 100000 = 0.1 seconds).

## License

Public Domain / MIT - Use freely for any purpose.

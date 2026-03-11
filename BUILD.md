# Building Snake - Quick Reference

## Docker-Based Cross-Compilation (Recommended)

### Prerequisites
- Docker installed and running
- No toolchains needed on host system

### Build All Architectures
```bash
# Method 1: Using Makefile
make docker-all

# Method 2: Using build script directly
./build-docker.sh

# Method 3: Using docker-compose (parallel builds)
mkdir -p build
docker-compose up
```

### Build Specific Architecture
```bash
# Choose one:
make docker-mips      # MIPS (big endian) - older OpenWRT routers
make docker-mipsel    # MIPSEL (little endian) - newer OpenWRT routers
make docker-armv7     # ARMv7 (32-bit ARM) - Raspberry Pi, many routers
make docker-armv8     # ARM64 (64-bit ARM) - newer devices
make docker-x86_64    # x86_64 (64-bit Intel/AMD)
make docker-i386      # i386 (32-bit Intel/AMD)
```

### Build Output
All binaries are placed in the `build/` directory:
```
build/
├── snake-mips      # For MIPS routers (big endian)
├── snake-mipsel    # For MIPS routers (little endian)
├── snake-armv7     # For ARMv7 devices
├── snake-arm64     # For ARM64/ARMv8 devices
├── snake-x86_64    # For x86_64 Linux
└── snake-i386      # For i386 Linux
```

## Native Compilation

### For Current System (macOS/Linux)
```bash
# Dynamic linking
make

# Static linking
make static

# Run
./snake
```

### With Local Toolchains
If you have cross-compilation toolchains installed:
```bash
make mips
make mipsel
make armv7
make armv8
make x86_64
make all-arch  # Build all at once
```

## Docker Images Used

- **dockcross/linux-mips** - MIPS big endian toolchain
- **dockcross/linux-mipsel** - MIPS little endian toolchain
- **dockcross/linux-armv7** - ARMv7 32-bit ARM toolchain
- **dockcross/linux-arm64** - ARM64/ARMv8 toolchain
- **amd64/alpine** - x86_64 with musl libc
- **i386/alpine** - i386 32-bit with musl libc

## Deployment to OpenWRT Device

1. Build for your device architecture:
   ```bash
   make docker-mipsel  # or appropriate arch
   ```

2. Transfer to device:
   ```bash
   scp build/snake-mipsel root@192.168.1.1:/tmp/snake
   ```

3. SSH and run:
   ```bash
   ssh root@192.168.1.1
   chmod +x /tmp/snake
   /tmp/snake
   ```

## Verify Binary
```bash
# Check what was built
file build/snake-*

# Check size
ls -lh build/

# Example output:
# snake-mips:   ELF 32-bit MSB executable, MIPS
# snake-armv7:  ELF 32-bit LSB executable, ARM
# snake-arm64:  ELF 64-bit LSB executable, ARM aarch64
```

## Troubleshooting

### Docker not found
```bash
# Install Docker:
# macOS: brew install --cask docker
# Linux: curl -fsSL https://get.docker.com | sh
```

### Permission denied on scripts
```bash
chmod +x build-docker.sh build-all.sh
```

### Build directory not created
```bash
mkdir -p build
```

### Docker image pull fails
```bash
# Pull manually:
docker pull dockcross/linux-mipsel
docker pull dockcross/linux-armv7
```

## Clean Build
```bash
make clean
```

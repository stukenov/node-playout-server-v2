# Node.js Playout Server v2

A Docker-based FFmpeg build with Intel Media SDK (libmfx) support for hardware-accelerated video processing, designed as the next iteration of the playout server infrastructure.

## Overview

This project provides a containerized FFmpeg environment with Intel QuickSync Video (QSV) hardware acceleration support through the Intel Media SDK. It's designed to be used as a base for building video playout and transcoding services.

## Features

- FFmpeg compiled with Intel Media SDK (libmfx) support
- Hardware-accelerated video encoding/decoding using Intel QuickSync
- Multi-stage Docker build for optimized image size
- Ubuntu 22.04 base image
- Ready for integration with playout server applications

## Prerequisites

- Docker
- Intel CPU with QuickSync Video support (for hardware acceleration)
- Host system with proper Intel GPU drivers

## Building

Build the Docker image:

```bash
docker build -t node-playout-server-v2 .
```

## Usage

### Basic FFmpeg Command

Run FFmpeg with hardware acceleration:

```bash
docker run --rm -v $(pwd):/app node-playout-server-v2 \
  ffmpeg -hwaccel qsv -i input.mp4 -c:v h264_qsv output.mp4
```

### Interactive Shell

Access the container shell:

```bash
docker run -it --rm -v $(pwd):/app node-playout-server-v2 /bin/bash
```

### Hardware-Accelerated Transcoding Example

Transcode video using Intel QuickSync:

```bash
docker run --rm -v $(pwd):/app node-playout-server-v2 \
  ffmpeg -hwaccel qsv -c:v h264_qsv -i input.mp4 \
  -c:v h264_qsv -preset fast -b:v 5M \
  -c:a aac -b:a 128k output.mp4
```

## Build Details

The Dockerfile uses a multi-stage build process:

1. **Stage 1**: Build Intel Media SDK (libmfx)
2. **Stage 2**: Build FFmpeg with libmfx support
3. **Stage 3**: Create final runtime image with compiled binaries

## Configuration

Environment variables:
- `LD_LIBRARY_PATH`: Set to include `/usr/local/lib` and `/opt/libmfx/lib`

## Integration

This Docker image can be used as a base for:
- Video transcoding services
- Live streaming servers
- Playout automation systems
- Broadcasting workflows

## Performance

Hardware acceleration provides significant performance benefits:
- 5-10x faster encoding compared to software encoding
- Lower CPU usage
- Better power efficiency
- Real-time processing of multiple streams

## Requirements for Hardware Acceleration

To use Intel QuickSync Video acceleration:

1. Intel CPU with integrated graphics (HD Graphics, Iris, or newer)
2. Proper GPU device access in Docker:
   ```bash
   docker run --device=/dev/dri:/dev/dri ...
   ```

## License

MIT License - see LICENSE file for details.

Copyright (c) 2025 Saken Tukenov

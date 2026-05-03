# Use Ubuntu as base image
FROM ubuntu:24.04 AS libmfx-build

# Install required packages
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    && rm -rf /var/lib/apt/lists/*

# -----------------------
# 2. Клонируем Media SDK (libmfx), собираем и устанавливаем.
# -----------------------
WORKDIR /libmfx
RUN git clone https://github.com/Intel-Media-SDK/MediaSDK.git . 

RUN mkdir build
WORKDIR /libmfx/build

# Configure and build libmfx
RUN cmake .. \
    -DCMAKE_INSTALL_PREFIX=/libmfx-install \
    -DBUILD_SAMPLES=OFF \
    -DBUILD_TUTORIALS=OFF \
    -DBUILD_TOOLS=OFF

RUN make -j$(nproc)
RUN make install

# ----------------------------------------------------------------------------
# Этап 2: Сборка FFmpeg
# ----------------------------------------------------------------------------
FROM ubuntu:24.04 AS ffmpeg-build

# Install build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    nasm \
    yasm \
    make \
    perl \
    cmake \
    && rm -rf /var/lib/apt/lists/*

# Copy libmfx from previous stage
COPY --from=libmfx-build /libmfx-install /opt/libmfx

WORKDIR /ffmpeg
RUN git clone https://git.ffmpeg.org/ffmpeg.git .

# Configure and build FFmpeg
RUN ./configure \
    --enable-libmfx \
    --extra-cflags="-I/opt/libmfx/include" \
    --extra-ldflags="-L/opt/libmfx/lib"

RUN make -j$(nproc)
RUN make install

# ----------------------------------------------------------------------------
# Финальный этап: "чистый" контейнер с FFmpeg
# ----------------------------------------------------------------------------
FROM ubuntu:24.04

# Copy FFmpeg and libmfx from previous stage
COPY --from=ffmpeg-build /usr/local /usr/local
COPY --from=ffmpeg-build /opt/libmfx /opt/libmfx

WORKDIR /app

# Set library path
ENV LD_LIBRARY_PATH=/usr/local/lib:/opt/libmfx/lib

# Example: show FFmpeg version on container start
CMD ["ffmpeg", "-version"]

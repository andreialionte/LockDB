# ============================================================
# Build stage
# ============================================================
FROM gcc:16.2-trixie AS builder

ARG BUILD_TLS=yes

RUN apt-get update && apt-get install -y \
    git \
    build-essential \
    cmake \
    nasm \
    autoconf \
    automake \
    libtool \
    pkg-config \
    uuid-dev \
    libcurl4-openssl-dev \
    libbz2-dev \
    zlib1g-dev \
    libsnappy-dev \
    liblz4-dev \
    libzstd-dev \
    libgflags-dev \
    tcl \
    tcl-tls \
    libssl-dev \
    libatomic1 \
    dos2unix \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /keydb

COPY . .

# Fix Windows CRLF line endings (scripts, Makefiles, configure scripts, asm)
RUN find . -path ./.git -prune -o -type f \
      \( -name "*.sh" -o -name "Makefile*" -o -name "*.mk" -o -name "configure*" -o -name "*.in" -o -name "*.asm" \) \
      -exec dos2unix {} + \
    && chmod +x src/mkreleasehdr.sh

RUN git submodule update --init --recursive

# NOTE: fastlock_x64.asm is NOT disabled anymore. It provides
# fastlock_lock / fastlock_unlock / fastlock_trylock.

RUN make BUILD_TLS=${BUILD_TLS} MALLOC=jemalloc -j$(nproc) \
    STD="-std=c++23" \
    KEYDB_CFLAGS="-O3 -march=x86-64-v3" \
    KEYDB_CXXFLAGS="-O3 -march=x86-64-v3 -include cstdint" \
    KEYDB_LDFLAGS="-static-libstdc++ -static-libgcc"

# ============================================================
# Runtime stage
# ============================================================
FROM debian:trixie-slim

RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    libbz2-dev \
    zlib1g-dev \
    libsnappy-dev \
    liblz4-dev \
    libzstd-dev \
    libgflags-dev \
    libatomic1 \
    tcl \
    tcl-tls \
    libssl-dev \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /keydb/src/keydb-server /usr/local/bin/
COPY --from=builder /keydb/src/keydb-cli /usr/local/bin/
COPY --from=builder /keydb/src/keydb-benchmark /usr/local/bin/
COPY --from=builder /keydb/src/keydb-check-rdb /usr/local/bin/
COPY --from=builder /keydb/src/keydb-check-aof /usr/local/bin/
COPY --from=builder /keydb/src/keydb-sentinel /usr/local/bin/
COPY --from=builder /keydb/src/keydb-diagnostic-tool /usr/local/bin/

WORKDIR /data
VOLUME /data

EXPOSE 6379

CMD ["keydb-server"]

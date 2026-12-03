FROM gcc:16.2-trixie

WORKDIR /workspace

RUN apt-get update && apt-get install -y \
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
    git \
    && rm -rf /var/lib/apt/lists/*

COPY . .

RUN find . -name "*.sh" -exec dos2unix {} + 2>/dev/null; \
    find . -name "*.mk" -exec dos2unix {} + 2>/dev/null; \
    find . -name "Makefile*" -exec dos2unix {} + 2>/dev/null; \
    find . -name "configure*" -exec dos2unix {} + 2>/dev/null; \
    chmod +x src/mkreleasehdr.sh

RUN git submodule update --init --recursive

# Copy FIFOCache plugin to rocksdb plugin directory
RUN cp -r deps/rocksdb-extensions/fifo_cache deps/rocksdb/plugin/fifo_cache

# Build rocksdb with FIFOCache plugin via CMake (builds librocksdb.a with FIFOCache included)
RUN cd deps/rocksdb && \
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DROCKSDB_PLUGINS=fifo_cache -DPORTABLE=1 -DUSE_SSE=1 -DFORCE_SSE42=1 -DCMAKE_CXX_FLAGS="-Wno-error=maybe-uninitialized -Wno-error=deprecated-copy -Wno-error=format-truncation" && \
    cmake --build build -j$(nproc) && \
    cmake --install build --prefix /workspace/deps/rocksdb/install && \
    cp /workspace/deps/rocksdb/install/lib/librocksdb.a /workspace/deps/rocksdb/librocksdb.a

# Build hiredis with SSL support
RUN cd deps/hiredis && make static && make libhiredis_ssl.a && test -f libhiredis_ssl.a && cp -f libhiredis_ssl.a /workspace/deps/hiredis/libhiredis_ssl.a; true

# Build other dependencies
RUN cd deps && make linenoise lua hdr_histogram jemalloc

# Build main project (link against rocksdb with FIFOCache built-in)
RUN make ENABLE_FLASH=yes
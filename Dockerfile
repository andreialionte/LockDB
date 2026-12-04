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

# Build AWS-LC (replaces OpenSSL) as static libraries
RUN cd deps/aws-lc && \
    cmake -S . -B build \
      -DCMAKE_BUILD_TYPE=Release \
      -DBUILD_SHARED_LIBS=OFF \
      -DBUILD_TESTING=OFF \
      -DBUILD_TOOL=OFF \
      -DDISABLE_GO=ON \
      -DDISABLE_PERL=ON \
      -DCMAKE_C_FLAGS="-ffunction-sections -fdata-sections" \
      -DCMAKE_CXX_FLAGS="-ffunction-sections -fdata-sections" && \
    cmake --build build -j$(nproc) && \
    mkdir -p lib && \
    cp build/ssl/libssl.a build/crypto/libcrypto.a lib/ && \
    cp build/ssl/libssl.a build/crypto/libcrypto.a . && \
    cp lib/libssl.a lib/libcrypto.a /usr/local/lib/

# Build rocksdb with FIFOCache plugin via CMake (builds librocksdb.a with FIFOCache included)
RUN cd deps/rocksdb && \
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DROCKSDB_PLUGINS=fifo_cache -DPORTABLE=1 -DUSE_SSE=1 -DFORCE_SSE42=1 -DCMAKE_CXX_FLAGS="-Wno-error=maybe-uninitialized -Wno-error=deprecated-copy -Wno-error=format-truncation" && \
    cmake --build build -j$(nproc) && \
    cmake --install build --prefix /workspace/deps/rocksdb/install && \
    cp /workspace/deps/rocksdb/install/lib/librocksdb.a /workspace/deps/rocksdb/librocksdb.a

# Build hiredis with SSL support (using AWS-LC)
RUN cd deps/hiredis && make static USE_SSL=1 OPENSSL_PREFIX=/workspace/deps/aws-lc && make libhiredis_ssl.a OPENSSL_PREFIX=/workspace/deps/aws-lc && \
    cp libhiredis.a /usr/local/lib/libhiredis.a && \
    cp libhiredis_ssl.a /usr/local/lib/libhiredis_ssl.a

# Build other dependencies
RUN cd deps && make linenoise lua hdr_histogram jemalloc && \
    mkdir -p /usr/include/jemalloc && \
    cp -r jemalloc/include/jemalloc/* /usr/include/jemalloc/ && \
    mkdir -p /usr/lib/pkgconfig && \
    cp jemalloc/jemalloc.pc /usr/lib/pkgconfig/ && \
    cp jemalloc/lib/libjemalloc.a /usr/lib/ && \
    cp aws-lc/libssl.a aws-lc/libcrypto.a /usr/local/lib/ && \
    cp rocksdb/librocksdb.a /usr/local/lib/librocksdb.a

# Build main project (link against rocksdb with FIFOCache built-in)
RUN make ENABLE_FLASH=yes BUILD_TLS=yes USE_SYSTEM_JEMALLOC=yes
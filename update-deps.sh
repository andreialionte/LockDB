#!/bin/bash
# update-deps.sh - Script to update all dependencies to latest versions
# Run this locally to update dependencies, then test and commit

set -e

echo "=== Updating dependencies ==="
echo ""

update_rocksdb() {
    echo "--- Updating RocksDB ---"
    cd deps/rocksdb
    git fetch origin
    LATEST_TAG=$(git tag -l 'v*' --sort=-v:refname | head -1)
    echo "Latest tag: $LATEST_TAG"
    git checkout $LATEST_TAG
    cd ../..
    git add deps/rocksdb
    echo "RocksDB updated to $LATEST_TAG"
}

update_jemalloc() {
    echo "--- Updating jemalloc ---"
    cd deps/jemalloc
    CURRENT=$(cat VERSION)
    LATEST=$(curl -s https://api.github.com/repos/jemalloc/jemalloc/releases/latest | jq -r .tag_name | sed 's/^v//')
    echo "Current: $CURRENT, Latest: $LATEST"
    if [ "$CURRENT" != "$LATEST" ]; then
        URL="https://github.com/jemalloc/jemalloc/releases/download/${LATEST}/jemalloc-${LATEST}.tar.bz2"
        curl -L $URL | tar xj
        rm -rf jemalloc
        mv jemalloc-${LATEST} jemalloc
        cd ../..
        git add deps/jemalloc
        echo "jemalloc updated to $LATEST"
    else
        cd ../..
        echo "jemalloc already at latest"
    fi
}

update_hiredis() {
    echo "--- Updating hiredis ---"
    cd deps/hiredis
    CURRENT=$(grep -o 'VERSION "[^"]*"' CMakeLists.txt 2>/dev/null | sed 's/.*"\(.*\)".*/\1/' || echo "unknown")
    LATEST=$(curl -s https://api.github.com/repos/redis/hiredis/releases/latest | jq -r .tag_name | sed 's/^v//')
    echo "Current: $CURRENT, Latest: $LATEST"
    if [ "$CURRENT" != "$LATEST" ] && [ "$LATEST" != "null" ]; then
        URL="https://github.com/redis/hiredis/archive/refs/tags/v${LATEST}.tar.gz"
        curl -L $URL | tar xz --strip-components=1
        cd ../..
        git add deps/hiredis
        echo "hiredis updated to $LATEST"
    else
        cd ../..
        echo "hiredis already at latest"
    fi
}

update_lua() {
    echo "--- Updating Lua ---"
    cd deps/lua
    CURRENT=$(grep LUA_RELEASE src/lua.h | sed 's/.*"\(.*\)".*/\1/')
    LATEST=$(curl -s https://api.github.com/repos/lua/lua/releases/latest | jq -r .tag_name | sed 's/^v//')
    echo "Current: $CURRENT, Latest: $LATEST"
    if [[ "$LATEST" == 5.1.* ]] && [ "$CURRENT" != "$LATEST" ]; then
        URL="https://www.lua.org/ftp/lua-${LATEST}.tar.gz"
        curl -L $URL | tar xz --strip-components=1
        cd ../..
        git add deps/lua
        echo "Lua updated to $LATEST"
    else
        cd ../..
        echo "Lua already at latest (or not 5.1.x)"
    fi
}

update_hdr_histogram() {
    echo "--- Updating hdr_histogram ---"
    cd deps/hdr_histogram
    CURRENT=$(grep -o 'HDR_HISTOGRAM_VERSION "[^"]*"' hdr_histogram.h 2>/dev/null | sed 's/.*"\(.*\)".*/\1/' || echo "0.11.2")
    LATEST=$(curl -s https://api.github.com/repos/HdrHistogram/HdrHistogram_c/releases/latest | jq -r .tag_name | sed 's/^v//')
    echo "Current: $CURRENT, Latest: $LATEST"
    if [ "$CURRENT" != "$LATEST" ] && [ "$LATEST" != "null" ]; then
        URL="https://github.com/HdrHistogram/HdrHistogram_c/archive/refs/tags/v${LATEST}.tar.gz"
        curl -L $URL | tar xz --strip-components=1
        cd ../..
        git add deps/hdr_histogram
        echo "hdr_histogram updated to $LATEST"
    else
        cd ../..
        echo "hdr_histogram already at latest"
    fi
}

update_concurrentqueue() {
    echo "--- Updating concurrentqueue ---"
    cd deps/concurrentqueue
    CURRENT=$(grep -o 'v[0-9]\+\.[0-9]\+' concurrentqueue.h | head -1 | sed 's/^v//' || echo "unknown")
    LATEST=$(curl -s https://api.github.com/repos/cameron314/concurrentqueue/releases/latest | jq -r .tag_name | sed 's/^v//')
    echo "Current: $CURRENT, Latest: $LATEST"
    if [ "$CURRENT" != "$LATEST" ] && [ "$LATEST" != "null" ]; then
        URL="https://github.com/cameron314/concurrentqueue/archive/refs/tags/v${LATEST}.tar.gz"
        curl -L $URL | tar xz --strip-components=1
        cd ../..
        git add deps/concurrentqueue
        echo "concurrentqueue updated to $LATEST"
    else
        cd ../..
        echo "concurrentqueue already at latest"
    fi
}

update_linenoise() {
    echo "--- Updating linenoise ---"
    cd deps/linenoise
    CURRENT=$(grep -o 'VERSION [0-9]\+\.[0-9]\+' linenoise.h | sed 's/VERSION //' || echo "unknown")
    LATEST=$(curl -s https://api.github.com/repos/antirez/linenoise/releases/latest | jq -r .tag_name | sed 's/^v//')
    echo "Current: $CURRENT, Latest: $LATEST"
    if [ "$CURRENT" != "$LATEST" ] && [ "$LATEST" != "null" ]; then
        URL="https://github.com/antirez/linenoise/archive/refs/tags/${LATEST}.tar.gz"
        curl -L $URL | tar xz --strip-components=1
        cd ../..
        git add deps/linenoise
        echo "linenoise updated to $LATEST"
    else
        cd ../..
        echo "linenoise already at latest"
    fi
}

update_memkind() {
    echo "--- Updating memkind ---"
    cd deps/memkind
    git fetch origin
    LATEST=$(git tag -l 'v*' --sort=-v:refname | head -1)
    echo "Latest tag: $LATEST"
    git checkout $LATEST
    cd ../..
    git add deps/memkind
    echo "memkind updated to $LATEST"
}

update_cpp_statsd() {
    echo "--- Updating cpp-statsd-client ---"
    cd deps/cpp-statsd-client
    git fetch origin
    LATEST=$(git tag -l 'v*' --sort=-v:refname | head -1)
    echo "Latest tag: $LATEST"
    git checkout $LATEST
    cd ../..
    git add deps/cpp-statsd-client
    echo "cpp-statsd-client updated to $LATEST"
}

# Run all updates
update_rocksdb
update_jemalloc
update_hiredis
update_lua
update_hdr_histogram
update_concurrentqueue
update_linenoise
update_memkind
update_cpp_statsd

echo ""
echo "=== All dependencies updated ==="
echo "Run 'make BUILD_TLS=yes -j$(nproc)' to build and test"
echo "Then commit the changes"
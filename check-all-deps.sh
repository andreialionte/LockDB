#!/bin/bash
# check-all-deps.sh - Comprehensive dependency version check for KeyDB

set -e

echo "=== KeyDB Dependency Version Check ==="
echo ""

check_update() {
    local name=$1
    local current=$2
    local latest=$3
    if [ "$current" != "$latest" ]; then
        echo "UPDATE: $name $current -> $latest"
        return 0
    else
        echo "OK:     $name $current"
        return 1
    fi
}

# RocksDB (submodule)
echo "--- Bundled Dependencies (deps/) ---"
echo ""
echo "RocksDB:"
cd deps/rocksdb
git fetch origin >/dev/null 2>&1
ROCKSDB_LATEST=$(git tag -l 'v*' --sort=-v:refname | head -1)
git tag --contains HEAD >/dev/null 2>&1 && ROCKSDB_CURRENT=$(git tag --contains HEAD | grep '^v' | sort -V | tail -1) || ROCKSDB_CURRENT="unknown"
cd ../..
check_update "RocksDB" "$ROCKSDB_CURRENT" "$ROCKSDB_LATEST"
echo ""

# jemalloc
echo "jemalloc:"
cd deps/jemalloc
JEMALLOC_CURRENT=$(cat VERSION 2>/dev/null || echo "unknown")
JEMALLOC_LATEST=$(curl -s https://api.github.com/repos/jemalloc/jemalloc/releases/latest | jq -r .tag_name 2>/dev/null | sed 's/^v//' || echo "unknown")
cd ../..
check_update "jemalloc" "$JEMALLOC_CURRENT" "$JEMALLOC_LATEST"
echo ""

# hiredis
echo "hiredis:"
cd deps/hiredis
HIREDIS_CURRENT=$(grep -o 'VERSION "[^"]*"' CMakeLists.txt 2>/dev/null | head -1 | sed 's/.*"\(.*\)".*/\1/' || echo "unknown")
HIREDIS_LATEST=$(curl -s https://api.github.com/repos/redis/hiredis/releases/latest | jq -r .tag_name 2>/dev/null | sed 's/^v//' || echo "unknown")
cd ../..
check_update "hiredis" "$HIREDIS_CURRENT" "$HIREDIS_LATEST"
echo ""

# Lua
echo "Lua:"
cd deps/lua
LUA_CURRENT=$(grep LUA_RELEASE src/lua.h | sed 's/.*"\(.*\)".*/\1/' 2>/dev/null || echo "unknown")
LUA_LATEST=$(curl -s https://api.github.com/repos/lua/lua/releases/latest | jq -r .tag_name 2>/dev/null | sed 's/^v//' || echo "unknown")
cd ../..
check_update "Lua" "$LUA_CURRENT" "$LUA_LATEST"
echo ""

# hdr_histogram
echo "hdr_histogram:"
cd deps/hdr_histogram
HDR_CURRENT=$(grep -o 'HDR_HISTOGRAM_VERSION "[^"]*"' hdr_histogram.h 2>/dev/null | sed 's/.*"\(.*\)".*/\1/' || echo "0.11.2")
HDR_LATEST=$(curl -s https://api.github.com/repos/HdrHistogram/HdrHistogram_c/releases/latest | jq -r .tag_name 2>/dev/null | sed 's/^v//' || echo "unknown")
cd ../..
check_update "hdr_histogram" "$HDR_CURRENT" "$HDR_LATEST"
echo ""

# concurrentqueue
echo "concurrentqueue:"
cd deps/concurrentqueue
CQ_CURRENT=$(grep -o 'version [0-9]\+\.[0-9]\+' concurrentqueue.h | head -1 | sed 's/version //' || echo "unknown")
CQ_LATEST=$(curl -s https://api.github.com/repos/cameron314/concurrentqueue/releases/latest | jq -r .tag_name 2>/dev/null | sed 's/^v//' || echo "unknown")
cd ../..
check_update "concurrentqueue" "$CQ_CURRENT" "$CQ_LATEST"
echo ""

# linenoise
echo "linenoise:"
cd deps/linenoise
LIN_CURRENT=$(grep -o 'VERSION [0-9]\+\.[0-9]\+' linenoise.h | sed 's/VERSION //' || echo "unknown")
LIN_LATEST=$(curl -s https://api.github.com/repos/antirez/linenoise/releases/latest | jq -r .tag_name 2>/dev/null | sed 's/^v//' || echo "unknown")
cd ../..
check_update "linenoise" "$LIN_CURRENT" "$LIN_LATEST"
echo ""

# memkind (submodule)
echo "memkind:"
cd deps/memkind
git fetch origin >/dev/null 2>&1
MEMKIND_LATEST=$(git tag -l 'v*' --sort=-v:refname | head -1)
git tag --contains HEAD >/dev/null 2>&1 && MEMKIND_CURRENT=$(git tag --contains HEAD | grep '^v' | sort -V | tail -1) || MEMKIND_CURRENT="unknown"
cd ../..
check_update "memkind" "$MEMKIND_CURRENT" "$MEMKIND_LATEST"
echo ""

# cpp-statsd-client (submodule)
echo "cpp-statsd-client:"
cd deps/cpp-statsd-client
git fetch origin >/dev/null 2>&1
CPP_LATEST=$(git tag -l 'v*' --sort=-v:refname | head -1)
git tag --contains HEAD >/dev/null 2>&1 && CPP_CURRENT=$(git tag --contains HEAD | grep '^v' | sort -V | tail -1) || CPP_CURRENT="unknown"
cd ../..
check_update "cpp-statsd-client" "$CPP_CURRENT" "$CPP_LATEST"
echo ""

# System libraries
echo "--- System Libraries (APT) ---"
echo ""
apt list --upgradable 2>/dev/null | grep -E '(libssl|libcurl|libzstd|lz4|snappy|rocksdb|jemalloc|hiredis|lua|memkind|uuid|bz2|zlib|gflags)' | while read line; do
    echo "APT: $line"
done
echo ""

echo "=== Done ==="
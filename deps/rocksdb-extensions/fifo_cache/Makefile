# FIFOCache static library for KeyDB

CXX := g++
AR := ar
CXXFLAGS := -std=c++20 -O3 -march=x86-64-v3 -fPIC -I. -I../../rocksdb/include -I../../rocksdb -Wall -Wextra -Wno-unused-parameter -DNDEBUG

SOURCES := fifo_cache.cc fifo_cache_plugin.cc
OBJECTS := $(SOURCES:.cc=.o)

TARGET := libfifo_cache.a

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(AR) rcs $@ $^

%.o: %.cc
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -f $(OBJECTS) $(TARGET)

static_lib: $(TARGET)

.PHONY: all clean static_lib
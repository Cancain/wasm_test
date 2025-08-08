# Makefile for C++ project with Emscripten

# Compiler and flags
CXX = /usr/lib/emscripten/emcc
CXXFLAGS = -std=c++17 -Wall -Wextra -g
LDFLAGS = 
EMCC = /usr/lib/emscripten/emcc

# Emscripten specific flags
EMCCFLAGS = -s WASM=1 -s EXPORTED_FUNCTIONS='["_main"]' -s EXPORTED_RUNTIME_METHODS='["ccall","cwrap"]'

# Directories
SRCDIR = src
BINDIR = bin
OBJDIR = obj

# Source files
SOURCES = $(wildcard $(SRCDIR)/*.cpp)
# If no src directory, use main.cpp in current directory
ifeq ($(SOURCES),)
SOURCES = main.cpp
endif

# Target files for Emscripten
TARGET_JS = $(BINDIR)/main.js
TARGET_WASM = $(BINDIR)/main.wasm

# Default target
all: $(TARGET_JS)

# Create directories if they don't exist
$(BINDIR):
	mkdir -p $(BINDIR)

$(OBJDIR):
	mkdir -p $(OBJDIR)

# Build the WebAssembly files
$(TARGET_JS): $(SOURCES) | $(BINDIR)
	$(CXX) $(CXXFLAGS) $(EMCCFLAGS) $(SOURCES) -o $(TARGET_JS)

# Simple build without src directory structure
build: main.cpp
	$(CXX) $(CXXFLAGS) $(EMCCFLAGS) main.cpp -o $(BINDIR)/main.js

# Run the program with Node.js
run: $(TARGET_JS)
	node $(TARGET_JS)

# Run with Node.js (simple version)
run-simple: build
	node $(BINDIR)/main.js

# Serve with a simple HTTP server (for browser testing)
serve: $(TARGET_JS)
	python3 -m http.server 8000

# Clean build files
clean:
	rm -rf $(OBJDIR) $(BINDIR)
	rm -f *.js *.wasm *.o

# Clean everything including the main executable
distclean: clean
	rm -f main.js main.wasm

# Show help
help:
	@echo "Available targets:"
	@echo "  all        - Build the project with Emscripten (default)"
	@echo "  build      - Build main.cpp directly with Emscripten"
	@echo "  run        - Build and run the program with Node.js"
	@echo "  run-simple - Build and run main.cpp with Node.js"
	@echo "  serve      - Start HTTP server for browser testing"
	@echo "  clean      - Remove object files and bin directory"
	@echo "  distclean  - Remove all build files including .js and .wasm"
	@echo "  help       - Show this help message"

# Phony targets
.PHONY: all build run run-simple serve clean distclean help 
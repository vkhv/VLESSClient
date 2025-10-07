.PHONY: build run install clean test help

help:
	@echo "VLESS Client - Makefile Commands"
	@echo "================================="
	@echo ""
	@echo "  make build      - Build the application in release mode"
	@echo "  make run        - Run the application in development mode"
	@echo "  make install    - Install Xray and build the .app bundle"
	@echo "  make app        - Build the .app bundle"
	@echo "  make clean      - Clean build artifacts"
	@echo "  make test       - Test the connection"
	@echo "  make deps       - Install dependencies (Xray)"
	@echo ""

build:
	@echo "Building VLESS Client..."
	@swift build -c release

run:
	@echo "Running VLESS Client..."
	@swift run

app: build
	@echo "Building .app bundle..."
	@./build-app.sh

install: deps app
	@echo "Installing to /Applications..."
	@./install.sh

deps:
	@echo "Installing dependencies..."
	@if ! command -v xray &> /dev/null; then \
		echo "Installing Xray via Homebrew..."; \
		brew install xray; \
	else \
		echo "Xray already installed"; \
	fi

clean:
	@echo "Cleaning build artifacts..."
	@rm -rf .build
	@rm -rf build
	@rm -rf *.xcodeproj

test:
	@./test-connection.sh


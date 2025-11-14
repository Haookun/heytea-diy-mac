# Makefile for Heytea GUI App

# Default target
.PHONY: build run clean

# Build the GUI app
build:
	swift build

# Run the GUI app
run: build
	.build/debug/HeyteaGUIApp

# Clean build artifacts
clean:
	swift package clean

# Build for release
release:
	swift build -c release

# Open in Xcode (if available)
xcode:
	swift package generate-xcodeproj
	open HeyteaGUIApp.xcodeproj
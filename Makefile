# Makefile for Heytea DIY

.PHONY: help install-deps build run clean build-app build-app-dmg

help:
	@echo "Heytea DIY Makefile"
	@echo ""
	@echo "Usage:"
	@echo "  make install-deps     Install Python dependencies"
	@echo "  make build            Build the CLI version (Python proxy)"
	@echo "  make run              Run the CLI version"
	@echo "  make build-app        Build the GUI application (.app bundle)"
	@echo "  make build-app-dmg    Build the GUI application and create DMG"
	@echo "  make clean            Clean build artifacts"

install-deps:
	@if [ ! -f "requirements.txt" ] || [ ! -s "requirements.txt" ]; then \
		echo "mitmproxy" > requirements.txt; \
		echo "requests_toolbelt" >> requirements.txt; \
	fi
	pip install -r requirements.txt

build:
	pyinstaller --onefile --hidden-import=mitmproxy.contentviews --hidden-import=mitmproxy.addons --add-data="heytea_addon.py:." --name heytea-diy main.py

run: build
	./dist/heytea-diy

# 构建GUI应用程序
build-app:
	./build_app.sh

# 构建GUI应用程序并创建DMG
build-app-dmg:
	./build_app.sh --dmg

clean:
	rm -rf build/
	rm -rf dist/
	rm -rf __pycache__/
	rm -rf *.spec
	rm -rf HeyteaDIY.app
	rm -rf HeyteaGUIApp/.build
	find . -name "*.pyc" -delete
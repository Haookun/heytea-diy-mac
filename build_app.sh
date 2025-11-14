#!/bin/bash

# 构建和打包macOS图形界面应用程序的统一脚本

set -e

APP_NAME="HeyteaDIY"
APP_BUNDLE="$APP_NAME.app"
APP_VERSION="1.0.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=========================================="
echo "Building $APP_NAME v$APP_VERSION"
echo "=========================================="

# 清理之前的构建
echo "Cleaning previous builds..."
rm -rf "$APP_BUNDLE"
rm -rf dist
rm -rf build

# 步骤1: 构建Python代理程序
echo ""
echo "Step 1: Building Python proxy (heytea-diy)..."
if [ ! -f "requirements.txt" ]; then
    echo "Creating requirements.txt..."
    echo "mitmproxy" > requirements.txt
    echo "requests_toolbelt" >> requirements.txt
fi

# 检查是否已安装pyinstaller
if ! command -v pyinstaller &> /dev/null; then
    echo "Installing pyinstaller..."
    pip install pyinstaller
fi

# 构建heytea-diy可执行文件
pyinstaller --onefile \
    --hidden-import=mitmproxy.contentviews \
    --hidden-import=mitmproxy.addons \
    --add-data="heytea_addon.py:." \
    --name heytea-diy \
    main.py

if [ ! -f "dist/heytea-diy" ]; then
    echo "Error: Failed to build heytea-diy"
    exit 1
fi

echo "✓ Python proxy built successfully"

# 步骤2: 构建Swift GUI应用程序
echo ""
echo "Step 2: Building Swift GUI application..."
cd "$SCRIPT_DIR/HeyteaGUIApp"

# 检查Swift是否可用
if ! command -v swift &> /dev/null; then
    echo "Error: Swift is not installed. Please install Xcode Command Line Tools:"
    echo "  xcode-select --install"
    exit 1
fi

# 构建Swift应用
swift build -c release

if [ ! -f ".build/release/HeyteaGUIApp" ]; then
    echo "Error: Failed to build Swift GUI application"
    exit 1
fi

echo "✓ Swift GUI application built successfully"

# 步骤3: 创建应用程序包
echo ""
echo "Step 3: Creating application bundle..."
cd "$SCRIPT_DIR"

# 创建应用程序包结构
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# 复制Swift可执行文件
cp "HeyteaGUIApp/.build/release/HeyteaGUIApp" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# 复制Python代理程序和脚本
cp "dist/heytea-diy" "$APP_BUNDLE/Contents/MacOS/"
cp "heytea-diy.sh" "$APP_BUNDLE/Contents/MacOS/"
cp "clean.sh" "$APP_BUNDLE/Contents/MacOS/"
cp "heytea_addon.py" "$APP_BUNDLE/Contents/MacOS/"
cp "main.py" "$APP_BUNDLE/Contents/MacOS/"
cp "requirements.txt" "$APP_BUNDLE/Contents/MacOS/"

# 设置执行权限
chmod +x "$APP_BUNDLE/Contents/MacOS/heytea-diy"
chmod +x "$APP_BUNDLE/Contents/MacOS/heytea-diy.sh"
chmod +x "$APP_BUNDLE/Contents/MacOS/clean.sh"

# 复制图标（如果存在）
if [ -f "heytea.ico" ]; then
    cp "heytea.ico" "$APP_BUNDLE/Contents/Resources/"
fi

# 创建 Info.plist
echo "Creating Info.plist..."
cat > "$APP_BUNDLE/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIconFile</key>
    <string>heytea.ico</string>
    <key>CFBundleIdentifier</key>
    <string>com.heytea.$APP_NAME</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$APP_VERSION</string>
    <key>CFBundleVersion</key>
    <string>$APP_VERSION</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSAppleEventsUsageDescription</key>
    <string>需要访问系统代理设置以配置网络代理</string>
</dict>
</plist>
EOF

echo "✓ Application bundle created"

# 步骤4: 清理临时文件
echo ""
echo "Step 4: Cleaning temporary files..."
rm -rf dist
rm -rf build
rm -f *.spec

echo ""
echo "=========================================="
echo "Build completed successfully!"
echo "=========================================="
echo "Application bundle: ./$APP_BUNDLE"
echo ""
echo "You can now:"
echo "  1. Double-click $APP_BUNDLE to run the application"
echo "  2. Or run: open $APP_BUNDLE"
echo ""

# 可选：创建DMG
if [ "$1" = "--dmg" ]; then
    echo "Creating DMG..."
    DMG_NAME="${APP_NAME}_${APP_VERSION}.dmg"
    hdiutil create -volname "$APP_NAME" -srcfolder "$APP_BUNDLE" -ov -format UDZO "$DMG_NAME"
    echo "DMG created: $DMG_NAME"
fi


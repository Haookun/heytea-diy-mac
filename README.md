## 一、macOS 使用教程

### 1. 包含的文件

从 [GitHub Release](https://github.com/BienBoy/heytea-diy/releases) 下载合适的程序 heytea-diy-macos-\*.zip，解压后，macOS 目录中应包含：

* `heytea-diy`
* `heytea-diy.sh`
* `clean.sh`

![下载三个文件](assets/下载三个文件.png)

---

### 2. 赋予执行权限（只用一次）

#### 启用"服务"菜单中的「在终端中打开」（若之前没有设置过）

步骤：

1. 打开「系统设置」或「系统偏好设置」

2. 前往：

   ```
   键盘 → 快捷键 → 服务（Services）
   ```

3. 在右侧找到：

   ```
   "文件与文件夹" → ✅ 勾选"在终端中打开"
   ```

![设置打开终端](assets/设置打开终端.png)

#### 使用方式：

1. 打开 Finder
2. 选中你想打开的文件夹（如"应用程序"）
3. **右键 → 服务 → 在终端中打开**

![mac打开终端](assets/mac打开终端.png)

剩下都在这个终端中操作即可。

在文件夹中右键打开终端，输入：

```bash
chmod +x heytea-diy
chmod +x heytea-diy.sh
chmod +x clean.sh  # 如果有的话
```

---

### 3. 配置代理

在终端使用 sudo 运行启动脚本（默认端口 8080）：

```bash
sudo ./heytea-diy.sh
```

![成功案例](assets/成功案例.png)

**验证是否生效**

打开浏览器访问：

```text
http://mitm.it
```

如果能看到页面内容，说明代理已经生效。

如想使用其他端口，如 9000 端口，可使用命名参数：

```bash
sudo ./heytea-diy.sh -p 9000
```

### 4. 上传杯贴

**准备图片**

将要上传的图片尺寸更改为 **596x832**，转换为 **png** 格式，并确保大小**小于 200KB**。图片必须是**纯黑白图像**（灰度图像）。

- **使用命令行版本**：将图片名称改为 **target.png** 并移动到**程序所在目录**。
- **使用图形界面版本**：在图形界面中直接选择图片，系统会自动验证并保存。

![图片存放](assets/图片存放.png)

**小程序点击上传**

手机在杯贴自定义页面点击右上角按钮后，点击收藏，以便能够在电脑端打开。

在电脑上打开小程序，进入绘制界面，随便绘制内容，并点击提交。如果配置正确，点击提交创作后，提交的内容已被替换。如下图所示:

<p align="center">
  <img src="assets/手机收藏.png" alt="手机收藏" style="width:30%;" />
  <img src="assets/上传杯贴.png" alt="上传杯贴" style="width:30%;" />
  <img src="assets/成功结果.png" alt="成功结果" style="width:30%;" />
</p>

---

### 5. 图形界面版本（推荐）

本项目提供了一个图形界面版本，提供更友好的用户体验。

#### 5.1 构建图形界面应用程序

**前置要求：**
- Python 3.x 和 pip
- Swift 5.0+ (通过 Xcode Command Line Tools 安装)
- PyInstaller (构建脚本会自动安装)

**构建步骤：**

1. 安装依赖：
   ```bash
   make install-deps
   # 或手动安装
   pip install -r requirements.txt
   pip install pyinstaller
   ```

2. 构建应用程序：
   ```bash
   # 使用 Makefile（推荐）
   make build-app
   
   # 或直接使用构建脚本
   ./build_app.sh
   ```

3. 构建完成后，会在当前目录生成 `HeyteaDIY.app` 应用程序。

4. （可选）创建 DMG 安装包：
   ```bash
   make build-app-dmg
   # 或
   ./build_app.sh --dmg
   ```

#### 5.2 使用图形界面

1. **启动应用程序**
   - 双击 `HeyteaDIY.app` 启动应用程序
   - 首次运行可能需要授予权限（系统设置 → 隐私与安全性）

2. **代理设置**
   - 在"代理设置"区域，可以设置代理端口（默认 8080）
   - 点击"启用代理"开关，系统会提示输入管理员密码（需要 sudo 权限）
   - 代理启动后，状态会显示"代理正在运行于端口 XXXX"
   - 可以通过访问 http://mitm.it 验证代理是否正常工作

3. **上传图片**
   - 点击"选择并上传图片"按钮
   - 选择一张 PNG 格式的图片
   - 系统会自动验证：
     - 图片尺寸必须为 596x832 像素
     - 图片必须是纯黑白图像（灰度图像）
   - 如果验证通过，图片会自动保存为 `target.png` 到应用程序包内
   - 如果验证失败，会弹出提示并要求重新选择

4. **关闭代理**
   - 点击"启用代理"开关关闭代理
   - 系统会自动清理网络代理设置

#### 5.3 图形界面功能

- ✅ **代理开关控制**：一键启动/停止代理，自动配置系统网络设置
- ✅ **图片上传和验证**：自动验证图片尺寸和颜色模式
- ✅ **代理状态显示**：实时显示代理运行状态
- ✅ **友好的错误提示**：操作失败时显示详细的错误信息
- ✅ **系统通知**：重要操作完成后发送系统通知

#### 5.4 项目结构

```
heytea-diy-mac/
├── HeyteaGUIApp/              # Swift GUI 源代码
│   ├── Sources/
│   │   └── HeyteaGUIApp/
│   │       ├── HeyteaGUIApp.swift    # 应用程序入口
│   │       ├── ContentView.swift     # 主界面
│   │       └── ProxyManager.swift    # 代理管理
│   └── Package.swift
├── main.py                     # Python 代理主程序
├── heytea_addon.py            # mitmproxy 插件
├── heytea-diy.sh              # 代理启动脚本
├── clean.sh                   # 代理清理脚本
├── build_app.sh               # 统一构建脚本
├── Makefile                   # 构建命令
└── README.md                  # 本文档
```

---

### 6. 关闭代理（重要！！）

**使用图形界面版本：**
- 在应用程序中点击"启用代理"开关关闭代理

**使用命令行版本：**
- 执行关闭脚本：
  ```bash
  sudo ./clean.sh
  ```

---

### 7. 常见问题

1. **提示无法打开"因为来自身份不明的开发者"**
   * 第一次运行二进制时，可能需要在「系统设置 → 隐私与安全性」里允许一次。可参考[在 Mac 上安全地打开 App - 官方 Apple 支持 (中国)](https://support.apple.com/zh-cn/102445)设置

2. **证书导入时弹出 GUI 提示**
   * 选择"始终信任" / "总是允许"即可；
   * 如多次弹出，请确认脚本使用的是 System.keychain，而不是登录钥匙串。

3. **程序结束后电脑断网**
   - 参考第 6 步，执行关闭脚本或使用图形界面关闭代理

4. **图形界面无法启动代理**
   - 确保已授予应用程序管理员权限
   - 检查终端中是否有错误信息
   - 尝试使用命令行版本验证代理程序是否正常工作

5. **图片验证失败**
   - 确保图片尺寸为 596x832 像素
   - 确保图片是纯黑白图像（灰度图像），不能包含彩色
   - 确保图片格式为 PNG

6. **构建失败**
   - 确保已安装 Xcode Command Line Tools：`xcode-select --install`
   - 确保已安装 Python 和 pip
   - 确保已安装 PyInstaller：`pip install pyinstaller`
import SwiftUI
import AppKit
import UniformTypeIdentifiers
@preconcurrency import UserNotifications

struct ContentView: View {
    @StateObject private var proxyManager = ProxyManager()
    @State private var isProxyToggleEnabled = false
    @State private var selectedImage: NSImage?
    @State private var imageValidationMessage = ""
    @State private var proxyStatusMessage = "代理未启动"
    @State private var selectedPort = 8080
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var alertTitle = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Heytea DIY 工具")
                    .font(.largeTitle)
                    .padding()
                
                // 代理开关部分
                GroupBox(label: Text("代理设置")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Toggle("启用代理", isOn: $isProxyToggleEnabled)
                            .onChange(of: isProxyToggleEnabled) { newValue in
                                if newValue {
                                    let port = selectedPort
                                    proxyManager.startProxy(port: port) { success, message in
                                        Task { @MainActor in
                                            if success {
                                                proxyStatusMessage = "代理正在运行于端口 \(port)"
                                                showNotification(title: "代理启动", message: "代理已在端口\(port)启动")
                                            } else {
                                                proxyStatusMessage = "代理启动失败"
                                                isProxyToggleEnabled = false
                                                showAlertMessage(title: "代理启动失败", message: message)
                                            }
                                        }
                                    }
                                } else {
                                    proxyManager.stopProxy() { success, message in
                                        Task { @MainActor in
                                            if success {
                                                proxyStatusMessage = "代理已停止"
                                                showNotification(title: "代理停止", message: "代理已成功停止")
                                            } else {
                                                showAlertMessage(title: "停止代理失败", message: message)
                                            }
                                        }
                                    }
                                }
                            }
                        
                        HStack {
                            Text("端口:")
                            TextField("端口", value: $selectedPort, formatter: NumberFormatter())
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .disabled(isProxyToggleEnabled)
                                .frame(width: 100)
                        }
                    }
                    .padding()
                }
                
                // 图片上传部分
                GroupBox(label: Text("图片上传")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Button("选择并上传图片") {
                            selectAndUploadImage()
                        }
                        .disabled(!isProxyToggleEnabled)
                        .padding(.bottom, 10)
                        
                        if let image = selectedImage {
                            Image(nsImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 150)
                                .onAppear {
                                    validateImage(image)
                                }
                        }
                        
                        Text(imageValidationMessage)
                            .foregroundColor(imageValidationMessage.contains("错误") || imageValidationMessage.contains("不是") ? .red : .green)
                    }
                    .padding()
                }
                
                // 代理验证部分
                GroupBox(label: Text("代理状态")) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(proxyStatusMessage)
                                .fontWeight(.medium)
                        }
                    }
                    .padding()
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Heytea DIY")
            .alert(alertTitle, isPresented: $showAlert) {
                Button("确定") { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    func selectAndUploadImage() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canCreateDirectories = false
        panel.canChooseFiles = true
        if #available(macOS 11.0, *) {
            panel.allowedContentTypes = [.png]
        } else {
            panel.allowedFileTypes = ["png"]
        }
        
        if panel.runModal() == .OK {
            if let url = panel.url {
                selectedImage = NSImage(contentsOf: url)
                
                if let image = selectedImage {
                    validateImage(image)
                    
                    if imageValidationMessage.contains("错误") || imageValidationMessage.contains("不是") {
                        showAlertMessage(title: "图片验证失败", message: imageValidationMessage + "\n请重新选择一张纯黑白图片。")
                        return
                    }
                    
                    // 保存图片为target.png
                    saveImageAsTarget(image, url: url)
                }
            }
        }
    }
    
    func validateImage(_ image: NSImage) {
        // 检查图片尺寸
        if Int(image.size.width) != 596 || Int(image.size.height) != 832 {
            imageValidationMessage = "✗ 错误：图片尺寸必须为596x832像素"
            return
        }
        
        if isBlackAndWhite(image) {
            imageValidationMessage = "✓ 图片为纯黑白图像，符合要求"
        } else {
            imageValidationMessage = "✗ 错误：图片不是纯黑白图像"
        }
    }
    
    func isBlackAndWhite(_ image: NSImage) -> Bool {
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return false
        }
        
        let width = cgImage.width
        let height = cgImage.height
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        let bitsPerComponent = 8
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: bitsPerComponent,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else {
            return false
        }
        
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let data = context.data else { return false }
        
        let pixelData = data.bindMemory(to: UInt8.self, capacity: bytesPerRow * height)
        
        for y in 0..<height {
            for x in 0..<width {
                let offset = y * bytesPerRow + x * bytesPerPixel
                let red = pixelData[offset]
                let green = pixelData[offset + 1]
                let blue = pixelData[offset + 2]
                
                // 检查是否为黑白像素 (R=G=B 且值为0或255)
                if !(red == green && green == blue && (red == 0 || red == 255)) {
                    // 允许灰度级黑白
                    if !(red == green && green == blue) {
                        return false
                    }
                }
            }
        }
        
        return true
    }
    
    func saveImageAsTarget(_ image: NSImage, url: URL) {
        // 保存图片到应用程序包的MacOS目录，这样heytea_addon.py可以找到它
        let bundlePath = Bundle.main.bundlePath
        let macosPath = bundlePath + "/Contents/MacOS"
        let targetURL = URL(fileURLWithPath: macosPath).appendingPathComponent("target.png")
        
        // 确保目录存在
        let fileManager = FileManager.default
        if !fileManager.fileExists(atPath: macosPath) {
            try? fileManager.createDirectory(atPath: macosPath, withIntermediateDirectories: true, attributes: nil)
        }
        
        do {
            let imageData = try Data(contentsOf: url)
            try imageData.write(to: targetURL)
            showNotification(title: "图片上传成功", message: "图片已保存为target.png，可以使用DIY功能了")
        } catch {
            showAlertMessage(title: "保存失败", message: "无法保存图片为target.png: \(error.localizedDescription)")
        }
    }
    
    func showAlertMessage(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
    
    func showNotification(title: String, message: String) {
        if #available(macOS 11.0, *) {
            // 使用新的 UserNotifications 框架
            let center = UNUserNotificationCenter.current()
            center.requestAuthorization(options: [.alert, .sound]) { granted, error in
                if granted {
                    let content = UNMutableNotificationContent()
                    content.title = title
                    content.body = message
                    content.sound = .default
                    
                    let request = UNNotificationRequest(
                        identifier: UUID().uuidString,
                        content: content,
                        trigger: nil
                    )
                    center.add(request)
                }
            }
        } else {
            // 兼容旧版本 macOS
            let notification = NSUserNotification()
            notification.title = title
            notification.informativeText = message
            notification.soundName = NSUserNotificationDefaultSoundName
            NSUserNotificationCenter.default.deliver(notification)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
import Foundation
import AppKit
import Security
import ServiceManagement

class ProxyManager: ObservableObject {
    @Published var isProxyRunning = false
    private var process: Process?
    
    init() {
        // 初始化
    }
    
    func startProxy(port: Int = 8080, completion: @escaping (Bool, String) -> Void) {
        guard !isProxyRunning else { 
            completion(true, "代理已经在运行")
            return 
        }
        
        // 获取脚本所在目录 - 优先从Bundle中查找，否则使用MacOS目录
        let bundlePath = Bundle.main.bundlePath
        let macosPath = bundlePath + "/Contents/MacOS"
        let scriptPath = Bundle.main.path(forResource: "heytea-diy", ofType: "sh") ?? 
                         (Bundle.main.path(forResource: "heytea-diy.sh", ofType: nil) ?? 
                          macosPath + "/heytea-diy.sh")
        
        // 检查脚本文件是否存在
        let fileManager = FileManager.default
        if !fileManager.fileExists(atPath: scriptPath) {
            completion(false, "未找到代理脚本: \(scriptPath)\n请确保heytea-diy.sh在应用程序包的Contents/MacOS目录中")
            return
        }
        
        // 脚本权限在构建时已设置，这里不需要额外设置
        
        // 使用osascript执行sudo命令，这样会弹出系统权限对话框
        // 转义脚本路径中的特殊字符
        let escapedScriptPath = scriptPath.replacingOccurrences(of: "\"", with: "\\\"")
        let appleScript = """
        do shell script "\\"\(escapedScriptPath)\\" -p \(port)" with administrator privileges
        """
        
        DispatchQueue.global(qos: .userInitiated).async {
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            task.arguments = ["-e", appleScript]
            
            let pipe = Pipe()
            task.standardOutput = pipe
            task.standardError = pipe
            
            do {
                try task.run()
                task.waitUntilExit()
                
                // 读取输出
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? ""
                
                // 等待短暂时间以确保启动
                Thread.sleep(forTimeInterval: 2.0)
                
                // 检查heytea-diy进程是否在运行
                let checkTask = Process()
                checkTask.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
                checkTask.arguments = ["-f", "heytea-diy"]
                let checkPipe = Pipe()
                checkTask.standardOutput = checkPipe
                checkTask.standardError = checkPipe
                
                do {
                    try checkTask.run()
                    checkTask.waitUntilExit()
                    
                    DispatchQueue.main.async {
                        if checkTask.terminationStatus == 0 || task.terminationStatus == 0 {
                            self.isProxyRunning = true
                            completion(true, "代理启动成功")
                        } else {
                            let errorString = output.isEmpty ? "启动失败，请检查权限设置" : output
                            completion(false, "代理启动失败: \(errorString)")
                        }
                    }
                } catch {
                    DispatchQueue.main.async {
                        if task.terminationStatus == 0 {
                            self.isProxyRunning = true
                            completion(true, "代理启动成功")
                        } else {
                            completion(false, "代理启动失败: \(output)")
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(false, "启动代理失败: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func stopProxy(completion: @escaping (Bool, String) -> Void) {
        // 运行清理脚本 - 需要使用sudo
        let bundlePath = Bundle.main.bundlePath
        let macosPath = bundlePath + "/Contents/MacOS"
        let cleanScriptPath = Bundle.main.path(forResource: "clean", ofType: "sh") ??
                              Bundle.main.path(forResource: "clean.sh", ofType: nil) ??
                              macosPath + "/clean.sh"
        
        if !FileManager.default.fileExists(atPath: cleanScriptPath) {
            completion(false, "未找到清理脚本: \(cleanScriptPath)")
            return
        }
        
        // 脚本权限在构建时已设置，这里不需要额外设置
        
        // 使用osascript执行sudo命令，这样会弹出系统权限对话框
        let escapedScriptPath = cleanScriptPath.replacingOccurrences(of: "\"", with: "\\\"")
        let appleScript = """
        do shell script "\\"\(escapedScriptPath)\\"" with administrator privileges
        """
        
        DispatchQueue.global(qos: .userInitiated).async {
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            task.arguments = ["-e", appleScript]
            
            let pipe = Pipe()
            task.standardOutput = pipe
            task.standardError = pipe
            
            do {
                try task.run()
                task.waitUntilExit()
                
                // 读取输出
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let output = String(data: data, encoding: .utf8) ?? ""
                
                DispatchQueue.main.async {
                    if task.terminationStatus == 0 {
                        self.isProxyRunning = false
                        self.process = nil
                        completion(true, "代理已停止")
                    } else {
                        let errorString = output.isEmpty ? "停止失败，请检查权限设置" : output
                        completion(false, "停止代理时出现错误: \(errorString)")
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(false, "执行清理脚本失败: \(error.localizedDescription)")
                }
            }
        }
    }
}
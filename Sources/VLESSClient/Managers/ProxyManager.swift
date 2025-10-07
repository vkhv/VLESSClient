import Foundation
import SystemConfiguration

class ProxyManager {
    static let shared = ProxyManager()
    
    private var originalProxySettings: [String: Any]?
    
    func enableSystemProxy(socksPort: Int = 10808, httpPort: Int = 10809) -> Bool {
        // Save current proxy settings
        saveCurrentProxySettings()
        
        // Set system proxy using networksetup
        let services = getNetworkServices()
        
        for service in services {
            // Set SOCKS proxy
            executeCommand("/usr/sbin/networksetup", args: [
                "-setsocksfirewallproxy",
                service,
                "127.0.0.1",
                String(socksPort)
            ])
            
            // Enable SOCKS proxy
            executeCommand("/usr/sbin/networksetup", args: [
                "-setsocksfirewallproxystate",
                service,
                "on"
            ])
            
            // Set web proxy (HTTP)
            executeCommand("/usr/sbin/networksetup", args: [
                "-setwebproxy",
                service,
                "127.0.0.1",
                String(httpPort)
            ])
            
            // Set secure web proxy (HTTPS)
            executeCommand("/usr/sbin/networksetup", args: [
                "-setsecurewebproxy",
                service,
                "127.0.0.1",
                String(httpPort)
            ])
        }
        
        return true
    }
    
    func disableSystemProxy() -> Bool {
        let services = getNetworkServices()
        
        for service in services {
            // Disable SOCKS proxy
            executeCommand("/usr/sbin/networksetup", args: [
                "-setsocksfirewallproxystate",
                service,
                "off"
            ])
            
            // Disable web proxy (HTTP)
            executeCommand("/usr/sbin/networksetup", args: [
                "-setwebproxystate",
                service,
                "off"
            ])
            
            // Disable secure web proxy (HTTPS)
            executeCommand("/usr/sbin/networksetup", args: [
                "-setsecurewebproxystate",
                service,
                "off"
            ])
        }
        
        return true
    }
    
    private func getNetworkServices() -> [String] {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/networksetup")
        task.arguments = ["-listallnetworkservices"]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        
        do {
            try task.run()
            task.waitUntilExit()
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8) {
                var services = output.components(separatedBy: "\n")
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                    .filter { !$0.isEmpty && !$0.hasPrefix("*") }
                
                // Remove the first line which is a header
                if !services.isEmpty {
                    services.removeFirst()
                }
                
                return services
            }
        } catch {
            print("Error getting network services: \(error)")
        }
        
        return []
    }
    
    @discardableResult
    private func executeCommand(_ command: String, args: [String]) -> String {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: command)
        task.arguments = args
        
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe
        
        do {
            try task.run()
            task.waitUntilExit()
            
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            return String(data: data, encoding: .utf8) ?? ""
        } catch {
            print("Error executing command: \(error)")
            return ""
        }
    }
    
    private func saveCurrentProxySettings() {
        // This would save the current proxy settings for restoration
        // Implementation depends on whether you want to restore exact settings
        originalProxySettings = [:]
    }
}


import Foundation
import Network
import Combine

enum VPNStatus: Equatable {
    case disconnected
    case connecting
    case connected
    case disconnecting
    case error(String)
    
    var displayText: String {
        switch self {
        case .disconnected: return "Отключен"
        case .connecting: return "Подключение..."
        case .connected: return "Подключен"
        case .disconnecting: return "Отключение..."
        case .error(let msg): return "Ошибка: \(msg)"
        }
    }
    
    static func == (lhs: VPNStatus, rhs: VPNStatus) -> Bool {
        switch (lhs, rhs) {
        case (.disconnected, .disconnected): return true
        case (.connecting, .connecting): return true
        case (.connected, .connected): return true
        case (.disconnecting, .disconnecting): return true
        case (.error(let a), .error(let b)): return a == b
        default: return false
        }
    }
}

class VPNManager: ObservableObject {
    static let shared = VPNManager()
    
    @Published var status: VPNStatus = .disconnected {
        didSet {
            // Уведомляем только при реальном изменении статуса (энергоэффективно)
            if status != oldValue {
                NotificationCenter.default.post(name: NSNotification.Name("VPNStatusChanged"), object: nil)
            }
        }
    }
    @Published var currentConfig: VLESSConfig?
    @Published var configs: [VLESSConfig] = []
    @Published var logs: [String] = []
    
    private var xrayProcess: Process?
    private var configURL: URL?
    private let fileManager = FileManager.default
    private let userDefaults = UserDefaults.standard
    
    // Ключи для UserDefaults
    private let lastConnectionKey = "lastVPNConnection"
    private let autoConnectKey = "autoConnectOnLaunch"
    
    private init() {
        loadConfigs()
    }
    
    // Автоподключение к последнему соединению
    func autoConnectIfNeeded() {
        // Проверяем включено ли автоподключение (по умолчанию включено)
        let autoConnect = userDefaults.bool(forKey: autoConnectKey)
        if !autoConnect && userDefaults.object(forKey: autoConnectKey) != nil {
            addLog("Автоподключение отключено в настройках")
            return
        }
        
        // Проверяем есть ли сохраненное подключение
        guard let lastConfigName = userDefaults.string(forKey: lastConnectionKey),
              let config = configs.first(where: { $0.name == lastConfigName }) else {
            addLog("Нет сохраненного подключения для автозапуска")
            return
        }
        
        addLog("🚀 Автоподключение к '\(config.name)'...")
        
        // Подключаемся сразу без задержки
        connect(with: config)
    }
    
    // Включить/отключить автоподключение
    func setAutoConnect(_ enabled: Bool) {
        userDefaults.set(enabled, forKey: autoConnectKey)
        addLog(enabled ? "✅ Автоподключение включено" : "❌ Автоподключение отключено")
    }
    
    // Проверить включено ли автоподключение
    func isAutoConnectEnabled() -> Bool {
        // По умолчанию включено, если настройка не задана
        return userDefaults.object(forKey: autoConnectKey) == nil ? true : userDefaults.bool(forKey: autoConnectKey)
    }
    
    // Сохранение последнего подключения
    private func saveLastConnection(_ config: VLESSConfig) {
        userDefaults.set(config.name, forKey: lastConnectionKey)
        addLog("💾 Сохранено последнее подключение: \(config.name)")
    }
    
    func addConfig(_ config: VLESSConfig) {
        configs.append(config)
        saveConfigs()
    }
    
    func updateConfig(_ config: VLESSConfig) {
        if let index = configs.firstIndex(where: { $0.id == config.id }) {
            configs[index] = config
            saveConfigs()
        }
    }
    
    func deleteConfig(_ config: VLESSConfig) {
        configs.removeAll { $0.id == config.id }
        saveConfigs()
    }
    
    func importFromURL(_ urlString: String) -> Bool {
        guard let config = VLESSURLParser.parse(urlString) else {
            return false
        }
        addConfig(config)
        return true
    }
    
    func connect(with config: VLESSConfig) {
        guard status != .connected && status != .connecting else {
            addLog("Уже подключен или выполняется подключение")
            return
        }
        
        status = .connecting
        currentConfig = config
        
        // Сохраняем последнее подключение для автозапуска
        saveLastConnection(config)
        
        addLog("Начинается подключение к \(config.name)...")
        
        // Create temporary config file
        let tempDir = fileManager.temporaryDirectory
        let configFile = tempDir.appendingPathComponent("xray-config.json")
        
        do {
            let xrayConfig = config.toXrayConfig()
            let jsonData = try JSONSerialization.data(withJSONObject: xrayConfig, options: .prettyPrinted)
            try jsonData.write(to: configFile)
            
            configURL = configFile
            addLog("Конфигурация сохранена: \(configFile.path)")
            
            // Start Xray process
            startXray(configPath: configFile.path)
            
        } catch {
            status = .error("Не удалось создать конфигурацию: \(error.localizedDescription)")
            addLog("Ошибка: \(error.localizedDescription)")
        }
    }
    
    func disconnect() {
        guard status == .connected || status == .connecting else {
            return
        }
        
        status = .disconnecting
        addLog("Отключение...")
        
        xrayProcess?.terminate()
        xrayProcess = nil
        
        // Clean up config file
        if let configURL = configURL {
            try? fileManager.removeItem(at: configURL)
            self.configURL = nil
        }
        
        status = .disconnected
        currentConfig = nil
        addLog("Отключен")
    }
    
    private func startXray(configPath: String) {
        let xrayPath = getXrayPath()
        
        guard fileManager.fileExists(atPath: xrayPath) else {
            status = .error("Xray не найден. Установите Xray-core.")
            addLog("Xray не найден по пути: \(xrayPath)")
            addLog("Установите Xray-core: brew install xray")
            return
        }
        
        let process = Process()
        process.executableURL = URL(fileURLWithPath: xrayPath)
        process.arguments = ["run", "-c", configPath]
        
        let outputPipe = Pipe()
        let errorPipe = Pipe()
        
        process.standardOutput = outputPipe
        process.standardError = errorPipe
        
        // Максимально энергоэффективное чтение логов
        let logQueue = DispatchQueue(label: "com.vlessclient.logs", qos: .background)
        var logBuffer: [String] = []
        var lastLogTime = Date()
        
        outputPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if let output = String(data: data, encoding: .utf8), !output.isEmpty {
                logQueue.async {
                    let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
                    logBuffer.append("Xray: \(trimmed)")
                    
                    // Батч-обработка логов каждые 5 секунд или при накоплении 10 сообщений
                    let now = Date()
                    if logBuffer.count >= 10 || now.timeIntervalSince(lastLogTime) >= 5.0 {
                        let batch = logBuffer.joined(separator: "\n")
                        logBuffer.removeAll()
                        lastLogTime = now
                        
                        DispatchQueue.main.async {
                            self?.addLog(batch)
                        }
                    }
                }
            }
        }
        
        errorPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            if let output = String(data: data, encoding: .utf8), !output.isEmpty {
                logQueue.async {
                    let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
                    logBuffer.append("Xray Error: \(trimmed)")
                    
                    // Батч-обработка логов каждые 5 секунд или при накоплении 10 сообщений
                    let now = Date()
                    if logBuffer.count >= 10 || now.timeIntervalSince(lastLogTime) >= 5.0 {
                        let batch = logBuffer.joined(separator: "\n")
                        logBuffer.removeAll()
                        lastLogTime = now
                        
                        DispatchQueue.main.async {
                            self?.addLog(batch)
                        }
                    }
                }
            }
        }
        
        process.terminationHandler = { [weak self] process in
            DispatchQueue.main.async {
                if process.terminationStatus == 0 {
                    self?.addLog("Xray завершился нормально")
                } else {
                    self?.status = .error("Xray завершился с кодом \(process.terminationStatus)")
                    self?.addLog("Xray завершился с кодом: \(process.terminationStatus)")
                }
            }
        }
        
        do {
            try process.run()
            xrayProcess = process
            
            // Give it a moment to start
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                if self?.xrayProcess?.isRunning == true {
                    self?.status = .connected
                    self?.addLog("Подключено! SOCKS: localhost:10808, HTTP: localhost:10809")
                    self?.setupSystemProxy()
                }
            }
            
        } catch {
            status = .error("Не удалось запустить Xray: \(error.localizedDescription)")
            addLog("Ошибка запуска: \(error.localizedDescription)")
        }
    }
    
    private func getXrayPath() -> String {
        // Check bundled resources first (for standalone distribution)
        if let bundledXray = Bundle.main.resourcePath.map({ "\($0)/xray" }),
           fileManager.fileExists(atPath: bundledXray) {
            return bundledXray
        }
        
        // Then check common system locations
        let homeDir = FileManager.default.homeDirectoryForCurrentUser.path
        let possiblePaths = [
            "\(homeDir)/.local/bin/xray",
            "/opt/homebrew/bin/xray",
            "/usr/local/bin/xray",
            "/usr/bin/xray"
        ]
        
        for path in possiblePaths {
            if fileManager.fileExists(atPath: path) {
                return path
            }
        }
        
        // Default to bundled (will show error if not found)
        return Bundle.main.resourcePath.map { "\($0)/xray" } ?? "/usr/local/bin/xray"
    }
    
    private func setupSystemProxy() {
        addLog("Для использования VPN настройте системный прокси:")
        addLog("SOCKS5: localhost:10808")
        addLog("HTTP: localhost:10809")
    }
    
    private func addLog(_ message: String) {
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        logs.insert("[\(timestamp)] \(message)", at: 0)
        
        // Keep only last 100 logs
        if logs.count > 100 {
            logs.removeLast()
        }
    }
    
    // MARK: - Persistence
    
    private func loadConfigs() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: "vless_configs"),
           let decoded = try? JSONDecoder().decode([VLESSConfig].self, from: data) {
            configs = decoded
        }
    }
    
    private func saveConfigs() {
        if let encoded = try? JSONEncoder().encode(configs) {
            UserDefaults.standard.set(encoded, forKey: "vless_configs")
        }
    }
}


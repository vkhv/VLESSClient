import SwiftUI
import AppKit

@main
struct VLESSClientApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var vpnManager = VPNManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vpnManager)
                .frame(minWidth: 500, minHeight: 400)
        }
        .commands {
            CommandGroup(replacing: .newItem) { }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var statusBarMenu: StatusBarMenu?
    var mainWindow: NSWindow?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSWindow.allowsAutomaticWindowTabbing = false
        
        // Create status bar item
        setupStatusBar()
        
        // Hide from dock (optional - закомментируйте если хотите видеть в Dock)
        // NSApp.setActivationPolicy(.accessory)
        
        // Find main window
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.mainWindow = NSApp.windows.first
        }
        
        // Автоподключение к последнему соединению
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            VPNManager.shared.autoConnectIfNeeded()
        }
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Don't quit when window is closed - keep running in menu bar
        return false
    }
    
    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            // Use SF Symbol for VPN icon
            let config = NSImage.SymbolConfiguration(pointSize: 16, weight: .regular)
            let image = NSImage(systemSymbolName: "network.badge.shield.half.filled", accessibilityDescription: "VPN")
            button.image = image?.withSymbolConfiguration(config)
            button.imagePosition = .imageLeading
        }
        
        // Create menu
        statusBarMenu = StatusBarMenu()
        statusItem?.menu = statusBarMenu?.menu
        
        // Subscribe to VPN status changes (энергоэффективно - только при изменениях)
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("VPNStatusChanged"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateStatusBarIcon()
        }
        
        // Initial update
        updateStatusBarIcon()
    }
    
    private func updateStatusBarIcon() {
        guard let button = statusItem?.button else { return }
        
        let vpnManager = VPNManager.shared
        let config = NSImage.SymbolConfiguration(pointSize: 16, weight: .regular)
        
        switch vpnManager.status {
        case .connected:
            // Green icon when connected
            let image = NSImage(systemSymbolName: "network.badge.shield.half.filled", accessibilityDescription: "VPN Connected")
            button.image = image?.withSymbolConfiguration(config)
            button.contentTintColor = .systemGreen
            
        case .connecting, .disconnecting:
            // Orange icon when connecting
            let image = NSImage(systemSymbolName: "network.badge.shield.half.filled", accessibilityDescription: "VPN Connecting")
            button.image = image?.withSymbolConfiguration(config)
            button.contentTintColor = .systemOrange
            
        case .error:
            // Red icon on error
            let image = NSImage(systemSymbolName: "network.slash", accessibilityDescription: "VPN Error")
            button.image = image?.withSymbolConfiguration(config)
            button.contentTintColor = .systemRed
            
        case .disconnected:
            // Gray icon when disconnected
            let image = NSImage(systemSymbolName: "network.badge.shield.half.filled", accessibilityDescription: "VPN Disconnected")
            button.image = image?.withSymbolConfiguration(config)
            button.contentTintColor = .systemGray
        }
    }
}

class StatusBarMenu: NSObject {
    let menu = NSMenu()
    
    override init() {
        super.init()
        setupMenu()
    }
    
    private func setupMenu() {
        // Status item
        let statusMenuItem = NSMenuItem()
        statusMenuItem.view = StatusMenuItemView()
        menu.addItem(statusMenuItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Quick connect to last config
        let connectItem = NSMenuItem(title: "Быстрое подключение", action: #selector(quickConnect), keyEquivalent: "c")
        connectItem.target = self
        menu.addItem(connectItem)
        
        // Disconnect
        let disconnectItem = NSMenuItem(title: "Отключить", action: #selector(disconnect), keyEquivalent: "d")
        disconnectItem.target = self
        menu.addItem(disconnectItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Show main window
        let showWindowItem = NSMenuItem(title: "Показать окно", action: #selector(showMainWindow), keyEquivalent: "o")
        showWindowItem.target = self
        menu.addItem(showWindowItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Quit
        let quitItem = NSMenuItem(title: "Выход", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }
    
    @objc func quickConnect() {
        let vpnManager = VPNManager.shared
        if let lastConfig = vpnManager.configs.first {
            vpnManager.connect(with: lastConfig)
        }
    }
    
    @objc func disconnect() {
        VPNManager.shared.disconnect()
    }
    
    @objc func showMainWindow() {
        NSApp.activate(ignoringOtherApps: true)
        
        // Show existing window or create new one
        if let window = NSApp.windows.first {
            window.makeKeyAndOrderFront(nil)
        } else {
            // If no window exists, create a new one by activating the app
            NSApp.activate(ignoringOtherApps: true)
        }
    }
    
    @objc func quit() {
        VPNManager.shared.disconnect()
        NSApp.terminate(nil)
    }
}

// Custom view for status menu item
class StatusMenuItemView: NSView {
    private let statusLabel = NSTextField(labelWithString: "")
    private let detailLabel = NSTextField(labelWithString: "")
    private let iconView = NSImageView()
    
    override init(frame frameRect: NSRect) {
        super.init(frame: NSRect(x: 0, y: 0, width: 250, height: 50))
        setupViews()
        updateStatus()
        
        // Подписываемся на изменения статуса (вместо постоянного таймера - энергоэффективно!)
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("VPNStatusChanged"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateStatus()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        // Icon
        iconView.frame = NSRect(x: 15, y: 12, width: 26, height: 26)
        let config = NSImage.SymbolConfiguration(pointSize: 22, weight: .regular)
        iconView.image = NSImage(systemSymbolName: "shield.fill", accessibilityDescription: "VPN")?.withSymbolConfiguration(config)
        iconView.contentTintColor = .systemGray
        addSubview(iconView)
        
        // Status label
        statusLabel.frame = NSRect(x: 50, y: 22, width: 180, height: 20)
        statusLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        statusLabel.textColor = .labelColor
        addSubview(statusLabel)
        
        // Detail label
        detailLabel.frame = NSRect(x: 50, y: 6, width: 180, height: 16)
        detailLabel.font = .systemFont(ofSize: 11)
        detailLabel.textColor = .secondaryLabelColor
        addSubview(detailLabel)
    }
    
    private func updateStatus() {
        let vpnManager = VPNManager.shared
        
        statusLabel.stringValue = vpnManager.status.displayText
        
        switch vpnManager.status {
        case .connected:
            iconView.contentTintColor = .systemGreen
            if let config = vpnManager.currentConfig {
                detailLabel.stringValue = config.name
            } else {
                detailLabel.stringValue = "Подключено к VPN"
            }
            
        case .connecting, .disconnecting:
            iconView.contentTintColor = .systemOrange
            detailLabel.stringValue = "Пожалуйста, подождите..."
            
        case .error(let message):
            iconView.contentTintColor = .systemRed
            detailLabel.stringValue = message
            
        case .disconnected:
            iconView.contentTintColor = .systemGray
            let count = vpnManager.configs.count
            detailLabel.stringValue = "Доступно подключений: \(count)"
        }
    }
}
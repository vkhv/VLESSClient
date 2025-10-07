import SwiftUI
import AppKit

struct AppsView: View {
    @EnvironmentObject var vpnManager: VPNManager
    @State private var searchText = ""
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text("📱 Приложения для проксирования")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Выберите приложения которые должны работать через VPN")
                    .foregroundColor(.secondary)
                    .font(.subheadline)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Search
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Поиск приложений...", text: $searchText)
                    .textFieldStyle(.plain)
            }
            .padding(8)
            .background(Color(NSColor.textBackgroundColor))
            .cornerRadius(8)
            .padding()
            
            // Apps list
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(filteredApps) { app in
                        AppProxyCard(app: app)
                    }
                }
                .padding()
            }
        }
    }
    
    var filteredApps: [ProxyApp] {
        if searchText.isEmpty {
            return ProxyApp.popularApps
        }
        return ProxyApp.popularApps.filter { app in
            app.name.localizedCaseInsensitiveContains(searchText) ||
            app.description.localizedCaseInsensitiveContains(searchText)
        }
    }
}

struct AppProxyCard: View {
    let app: ProxyApp
    @State private var isExpanded = false
    @State private var showCopied = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            Button(action: { withAnimation { isExpanded.toggle() } }) {
                HStack(spacing: 12) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(app.color.opacity(0.2))
                            .frame(width: 44, height: 44)
                        
                        Image(systemName: app.icon)
                            .font(.title3)
                            .foregroundColor(app.color)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(app.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text(app.description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                .padding()
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            if isExpanded {
                Divider()
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 16) {
                    // Method tabs
                    if app.hasBuiltInProxy && app.terminalCommand != nil {
                        HStack(spacing: 0) {
                            ProxyMethodButton(
                                title: "Встроенная настройка",
                                icon: "gearshape.2",
                                isSelected: true
                            )
                            ProxyMethodButton(
                                title: "Через терминал",
                                icon: "terminal",
                                isSelected: false
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    // Built-in proxy settings
                    if app.hasBuiltInProxy {
                        GroupBox {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Настройка внутри приложения", systemImage: "gearshape.2")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                
                                ForEach(Array(app.builtInProxySteps.enumerated()), id: \.offset) { index, step in
                                    HStack(alignment: .top, spacing: 8) {
                                        Text("\(index + 1).")
                                            .fontWeight(.semibold)
                                            .foregroundColor(.blue)
                                        Text(step)
                                            .font(.callout)
                                    }
                                }
                                
                                ProxySettings()
                                    .padding(.top, 8)
                            }
                            .padding(8)
                        }
                        .padding(.horizontal)
                    }
                    
                    // Terminal command
                    if let command = app.terminalCommand {
                        GroupBox {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Запуск через терминал", systemImage: "terminal")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                
                                Text("Запустите приложение с прокси через терминал:")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                HStack {
                                    Text(command)
                                        .font(.system(.caption, design: .monospaced))
                                        .textSelection(.enabled)
                                        .padding(8)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color(NSColor.textBackgroundColor))
                                        .cornerRadius(6)
                                    
                                    Button(action: {
                                        NSPasteboard.general.clearContents()
                                        NSPasteboard.general.setString(command, forType: .string)
                                        showCopied = true
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                            showCopied = false
                                        }
                                    }) {
                                        Image(systemName: showCopied ? "checkmark" : "doc.on.doc")
                                            .foregroundColor(showCopied ? .green : .blue)
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                            .padding(8)
                        }
                        .padding(.horizontal)
                    }
                    
                    // Additional notes
                    if !app.notes.isEmpty {
                        GroupBox {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("Дополнительно", systemImage: "info.circle")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                
                                Text(app.notes)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(8)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
        }
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        )
    }
}

struct ProxyMethodButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icon)
            Text(title)
                .font(.caption)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
        .background(isSelected ? Color.blue.opacity(0.2) : Color.clear)
        .cornerRadius(6)
    }
}

struct ProxySettings: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Укажите эти параметры:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(spacing: 16) {
                SettingItem(label: "Тип", value: "SOCKS5")
                SettingItem(label: "Сервер", value: "127.0.0.1")
                SettingItem(label: "Порт", value: "10808")
            }
            
            Text("Или для HTTP прокси: 127.0.0.1:10809")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color.blue.opacity(0.05))
        .cornerRadius(8)
    }
}

struct SettingItem: View {
    let label: String
    let value: String
    @State private var showCopied = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
            
            HStack(spacing: 4) {
                Text(value)
                    .font(.system(.caption, design: .monospaced))
                    .fontWeight(.semibold)
                    .textSelection(.enabled)
                
                Button(action: {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(value, forType: .string)
                    showCopied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        showCopied = false
                    }
                }) {
                    Image(systemName: showCopied ? "checkmark" : "doc.on.doc.fill")
                        .font(.caption2)
                        .foregroundColor(showCopied ? .green : .blue)
                }
                .buttonStyle(.borderless)
            }
        }
    }
}

// MARK: - Data Model

struct ProxyApp: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let icon: String
    let color: Color
    let hasBuiltInProxy: Bool
    let builtInProxySteps: [String]
    let terminalCommand: String?
    let notes: String
    
    static let popularApps: [ProxyApp] = [
        ProxyApp(
            name: "Telegram",
            description: "Мессенджер",
            icon: "paperplane.fill",
            color: .blue,
            hasBuiltInProxy: true,
            builtInProxySteps: [
                "Откройте Settings (⌘,)",
                "Advanced → Connection type",
                "Выберите \"Use custom proxy\"",
                "Выберите SOCKS5",
                "Укажите параметры ниже"
            ],
            terminalCommand: nil,
            notes: "Telegram имеет встроенную поддержку SOCKS5 прокси"
        ),
        
        ProxyApp(
            name: "Chrome/Chromium",
            description: "Браузер Google",
            icon: "globe",
            color: .green,
            hasBuiltInProxy: false,
            builtInProxySteps: [],
            terminalCommand: "open -a \"Google Chrome\" --args --proxy-server=\"socks5://127.0.0.1:10808\"",
            notes: "Рекомендуется использовать расширение SwitchyOmega для удобного переключения. Команда запускает Chrome с прокси сразу."
        ),
        
        ProxyApp(
            name: "Firefox",
            description: "Браузер Mozilla",
            icon: "globe",
            color: .orange,
            hasBuiltInProxy: true,
            builtInProxySteps: [
                "Откройте Settings (⌘,)",
                "Прокрутите вниз к \"Network Settings\"",
                "Нажмите \"Settings...\"",
                "Выберите \"Manual proxy configuration\"",
                "В SOCKS Host укажите параметры ниже",
                "Выберите \"SOCKS v5\"",
                "Отметьте \"Proxy DNS when using SOCKS v5\""
            ],
            terminalCommand: nil,
            notes: "Firefox имеет встроенную настройку прокси в настройках"
        ),
        
        ProxyApp(
            name: "Terminal",
            description: "Командная строка",
            icon: "terminal.fill",
            color: .gray,
            hasBuiltInProxy: false,
            builtInProxySteps: [],
            terminalCommand: "export all_proxy=socks5://127.0.0.1:10808 && export http_proxy=http://127.0.0.1:10809 && export https_proxy=http://127.0.0.1:10809",
            notes: "Добавьте команду в ~/.zshrc или ~/.bash_profile для постоянного использования"
        ),
        
        ProxyApp(
            name: "Git",
            description: "Система контроля версий",
            icon: "arrow.triangle.branch",
            color: .red,
            hasBuiltInProxy: false,
            builtInProxySteps: [],
            terminalCommand: "git config --global http.proxy http://127.0.0.1:10809 && git config --global https.proxy http://127.0.0.1:10809",
            notes: "После выполнения команды все git операции будут через прокси. Для отмены: git config --global --unset http.proxy"
        ),
        
        ProxyApp(
            name: "Slack",
            description: "Корпоративный мессенджер",
            icon: "message.fill",
            color: .purple,
            hasBuiltInProxy: true,
            builtInProxySteps: [
                "Откройте Preferences (⌘,)",
                "Advanced → Network",
                "Proxy: Manual",
                "Type: SOCKS",
                "Укажите параметры ниже"
            ],
            terminalCommand: nil,
            notes: "Slack поддерживает SOCKS прокси в настройках"
        ),
        
        ProxyApp(
            name: "Discord",
            description: "Голосовой и текстовый чат",
            icon: "message.badge.filled.fill",
            color: .indigo,
            hasBuiltInProxy: false,
            builtInProxySteps: [],
            terminalCommand: "open -a Discord --args --proxy-server=\"socks5://127.0.0.1:10808\"",
            notes: "Discord не имеет встроенных настроек прокси, но можно запустить с параметрами"
        ),
        
        ProxyApp(
            name: "Docker",
            description: "Контейнеризация",
            icon: "shippingbox.fill",
            color: .cyan,
            hasBuiltInProxy: false,
            builtInProxySteps: [],
            terminalCommand: "export http_proxy=http://127.0.0.1:10809 && export https_proxy=http://127.0.0.1:10809 && docker pull ...",
            notes: "Установите переменные окружения перед запуском docker команд"
        ),
        
        ProxyApp(
            name: "VS Code",
            description: "Редактор кода",
            icon: "chevron.left.forwardslash.chevron.right",
            color: .blue,
            hasBuiltInProxy: true,
            builtInProxySteps: [
                "Откройте Settings (⌘,)",
                "Найдите \"proxy\"",
                "В \"Http: Proxy\" введите:",
                "http://127.0.0.1:10809"
            ],
            terminalCommand: nil,
            notes: "VS Code поддерживает HTTP прокси для расширений и обновлений"
        ),
        
        ProxyApp(
            name: "curl/wget",
            description: "HTTP клиенты",
            icon: "arrow.down.circle.fill",
            color: .green,
            hasBuiltInProxy: false,
            builtInProxySteps: [],
            terminalCommand: "curl -x socks5://127.0.0.1:10808 https://example.com",
            notes: "Для wget используйте: wget -e use_proxy=yes -e http_proxy=127.0.0.1:10809 URL"
        )
    ]
}

import SwiftUI

struct HelpView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("📚 Инструкция по использованию")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("После подключения VPN доступны прокси на:")
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 20) {
                        ProxyInfoBox(title: "SOCKS5", value: "127.0.0.1:10808")
                        ProxyInfoBox(title: "HTTP/HTTPS", value: "127.0.0.1:10809")
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(12)
                
                Divider()
                
                // SwitchyOmega Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "globe.badge.chevron.backward")
                            .font(.title2)
                            .foregroundColor(.blue)
                        Text("Настройка SwitchyOmega для браузера")
                            .font(.headline)
                    }
                    
                    Text("SwitchyOmega — популярное расширение для управления прокси в Chrome и Firefox")
                        .foregroundColor(.secondary)
                        .font(.subheadline)
                    
                    // Installation
                    GroupBox(label: Label("Шаг 1: Установка", systemImage: "1.circle.fill")) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Установите расширение из магазина:")
                                .fontWeight(.medium)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("• Chrome:")
                                    Link("Chrome Web Store", destination: URL(string: "https://chrome.google.com/webstore/detail/proxy-switchyomega/padekgcemlokbadohgkifijomclgjgif")!)
                                        .font(.caption)
                                }
                                
                                HStack {
                                    Text("• Firefox:")
                                    Link("Firefox Add-ons", destination: URL(string: "https://addons.mozilla.org/firefox/addon/switchyomega/")!)
                                        .font(.caption)
                                }
                                
                                HStack {
                                    Text("• Edge:")
                                    Link("Edge Add-ons", destination: URL(string: "https://microsoftedge.microsoft.com/addons/detail/proxy-switchyomega/fdbloeknjpnloaggplaobopplkdhnikc")!)
                                        .font(.caption)
                                }
                            }
                            .padding(.leading, 8)
                        }
                        .padding(8)
                    }
                    
                    // Configuration
                    GroupBox(label: Label("Шаг 2: Создание профиля", systemImage: "2.circle.fill")) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("После установки кликните на иконку SwitchyOmega → Options")
                                .fontWeight(.medium)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("1. Нажмите \"New Profile\" → введите имя, например \"VLESS VPN\"")
                                Text("2. Выберите тип: \"Proxy Profile\"")
                                Text("3. Нажмите \"Create\"")
                            }
                            .font(.callout)
                            .padding(.leading, 8)
                        }
                        .padding(8)
                    }
                    
                    // Settings
                    GroupBox(label: Label("Шаг 3: Настройки профиля", systemImage: "3.circle.fill")) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("В созданном профиле укажите:")
                                .fontWeight(.medium)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                SettingRow(parameter: "Protocol", value: "SOCKS5", highlighted: true)
                                SettingRow(parameter: "Server", value: "127.0.0.1", highlighted: true)
                                SettingRow(parameter: "Port", value: "10808", highlighted: true)
                            }
                            .padding(12)
                            .background(Color.blue.opacity(0.05))
                            .cornerRadius(8)
                            
                            Text("💡 Совет: Можно также использовать HTTP прокси на порту 10809")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.top, 4)
                            
                            Text("Нажмите \"Apply changes\" внизу страницы")
                                .font(.callout)
                                .fontWeight(.medium)
                                .padding(.top, 8)
                        }
                        .padding(8)
                    }
                    
                    // Usage
                    GroupBox(label: Label("Шаг 4: Использование", systemImage: "4.circle.fill")) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Включение VPN в браузере:")
                                .fontWeight(.medium)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 8) {
                                    Image(systemName: "1.circle")
                                        .foregroundColor(.blue)
                                    Text("Подключите VPN в этом приложении")
                                }
                                
                                HStack(spacing: 8) {
                                    Image(systemName: "2.circle")
                                        .foregroundColor(.blue)
                                    Text("Кликните на иконку SwitchyOmega в браузере")
                                }
                                
                                HStack(spacing: 8) {
                                    Image(systemName: "3.circle")
                                        .foregroundColor(.blue)
                                    Text("Выберите профиль \"VLESS VPN\"")
                                }
                                
                                HStack(spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text("Готово! Весь трафик браузера через VPN")
                                        .fontWeight(.semibold)
                                }
                            }
                            .font(.callout)
                        }
                        .padding(8)
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(12)
                
                Divider()
                
                // Alternative methods
                VStack(alignment: .leading, spacing: 12) {
                    Text("🔧 Другие способы использования")
                        .font(.headline)
                    
                    // Terminal
                    GroupBox(label: Label("Терминал", systemImage: "terminal")) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Для использования в командной строке:")
                                .font(.callout)
                            
                            CodeBlock(code: """
                                export all_proxy=socks5://127.0.0.1:10808
                                export http_proxy=http://127.0.0.1:10809
                                export https_proxy=http://127.0.0.1:10809
                                """)
                            
                            Text("После этого все команды (curl, wget, git) будут работать через VPN")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(8)
                    }
                    
                    // System-wide
                    GroupBox(label: Label("Системный прокси (весь macOS)", systemImage: "gearshape.2")) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Для использования VPN во всех приложениях:")
                                .font(.callout)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("1. Системные настройки → Сеть")
                                Text("2. Выберите ваше подключение (Wi-Fi / Ethernet)")
                                Text("3. Нажмите \"Дополнительно\" → вкладка \"Прокси\"")
                                Text("4. Включите \"SOCKS прокси\":")
                                Text("   • Сервер: 127.0.0.1")
                                    .padding(.leading, 12)
                                Text("   • Порт: 10808")
                                    .padding(.leading, 12)
                                Text("5. Нажмите \"OK\" и \"Применить\"")
                            }
                            .font(.caption)
                        }
                        .padding(8)
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(12)
                
                // Test
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "checkmark.shield")
                            .font(.title2)
                            .foregroundColor(.green)
                        Text("Проверка работы VPN")
                            .font(.headline)
                    }
                    
                    Text("Откройте в браузере с включенным SwitchyOmega:")
                        .font(.callout)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Link("🌐 https://ipinfo.io", destination: URL(string: "https://ipinfo.io")!)
                            .font(.callout)
                        
                        Text("Вы должны увидеть IP вашего VPN сервера, а не реальный IP")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(12)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(12)
            }
            .padding()
        }
    }
}

struct ProxyInfoBox: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(.body, design: .monospaced))
                .fontWeight(.semibold)
                .textSelection(.enabled)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(8)
    }
}

struct SettingRow: View {
    let parameter: String
    let value: String
    var highlighted: Bool = false
    
    var body: some View {
        HStack {
            Text(parameter)
                .fontWeight(.medium)
                .frame(width: 100, alignment: .leading)
            
            Text(value)
                .font(.system(.body, design: .monospaced))
                .fontWeight(highlighted ? .bold : .regular)
                .foregroundColor(highlighted ? .blue : .primary)
                .textSelection(.enabled)
            
            Spacer()
            
            if highlighted {
                Button(action: {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(value, forType: .string)
                }) {
                    Image(systemName: "doc.on.doc")
                        .font(.caption)
                }
                .buttonStyle(.borderless)
                .help("Копировать")
            }
        }
    }
}

struct CodeBlock: View {
    let code: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                Button(action: {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(code, forType: .string)
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.on.doc")
                        Text("Копировать")
                    }
                    .font(.caption)
                }
                .buttonStyle(.borderless)
            }
            .padding(8)
            .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
            
            Text(code)
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(NSColor.textBackgroundColor))
        }
        .cornerRadius(6)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        )
    }
}

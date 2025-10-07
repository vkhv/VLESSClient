import SwiftUI

struct AddConfigView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var vpnManager: VPNManager
    
    @State private var name = "New VLESS"
    @State private var address = ""
    @State private var port = "443"
    @State private var uuid = ""
    @State private var network = "tcp"
    @State private var security = "reality"
    @State private var publicKey = ""
    @State private var shortId = ""
    @State private var serverName = ""
    @State private var fingerprint = "chrome"
    @State private var spiderX = "/"
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Новое подключение")
                    .font(.headline)
                
                Spacer()
                
                Button("Отмена") {
                    dismiss()
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Form
            Form {
                Section("Основное") {
                    TextField("Название", text: $name)
                    TextField("Адрес сервера", text: $address)
                    TextField("Порт", text: $port)
                    TextField("UUID", text: $uuid)
                }
                
                Section("Настройки") {
                    Picker("Сеть", selection: $network) {
                        Text("TCP").tag("tcp")
                        Text("WebSocket").tag("ws")
                        Text("gRPC").tag("grpc")
                    }
                    
                    Picker("Безопасность", selection: $security) {
                        Text("None").tag("none")
                        Text("TLS").tag("tls")
                        Text("REALITY").tag("reality")
                    }
                }
                
                if security == "reality" {
                    Section("REALITY") {
                        TextField("Public Key", text: $publicKey)
                        TextField("Short ID", text: $shortId)
                        TextField("Server Name (SNI)", text: $serverName)
                        TextField("Fingerprint", text: $fingerprint)
                        TextField("Spider X", text: $spiderX)
                    }
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            
            Divider()
            
            // Footer
            HStack {
                Spacer()
                
                Button("Сохранить") {
                    saveConfig()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isValid)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
        }
        .frame(width: 500, height: 600)
    }
    
    private var isValid: Bool {
        !name.isEmpty && !address.isEmpty && !uuid.isEmpty && Int(port) != nil
    }
    
    private func saveConfig() {
        guard let portInt = Int(port) else { return }
        
        let config = VLESSConfig(
            name: name,
            address: address,
            port: portInt,
            uuid: uuid,
            encryption: "none",
            network: network,
            security: security,
            publicKey: publicKey.isEmpty ? nil : publicKey,
            shortId: shortId.isEmpty ? nil : shortId,
            spiderX: spiderX.isEmpty ? nil : spiderX,
            serverName: serverName.isEmpty ? nil : serverName,
            fingerprint: fingerprint.isEmpty ? nil : fingerprint
        )
        
        vpnManager.addConfig(config)
        dismiss()
    }
}

struct EditConfigView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var vpnManager: VPNManager
    
    let config: VLESSConfig
    
    @State private var name: String
    @State private var address: String
    @State private var port: String
    @State private var uuid: String
    @State private var network: String
    @State private var security: String
    @State private var publicKey: String
    @State private var shortId: String
    @State private var serverName: String
    @State private var fingerprint: String
    @State private var spiderX: String
    
    init(config: VLESSConfig) {
        self.config = config
        _name = State(initialValue: config.name)
        _address = State(initialValue: config.address)
        _port = State(initialValue: String(config.port))
        _uuid = State(initialValue: config.uuid)
        _network = State(initialValue: config.network)
        _security = State(initialValue: config.security)
        _publicKey = State(initialValue: config.publicKey ?? "")
        _shortId = State(initialValue: config.shortId ?? "")
        _serverName = State(initialValue: config.serverName ?? "")
        _fingerprint = State(initialValue: config.fingerprint ?? "chrome")
        _spiderX = State(initialValue: config.spiderX ?? "/")
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Редактировать подключение")
                    .font(.headline)
                
                Spacer()
                
                Button("Отмена") {
                    dismiss()
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            Divider()
            
            // Form
            Form {
                Section("Основное") {
                    TextField("Название", text: $name)
                    TextField("Адрес сервера", text: $address)
                    TextField("Порт", text: $port)
                    TextField("UUID", text: $uuid)
                }
                
                Section("Настройки") {
                    Picker("Сеть", selection: $network) {
                        Text("TCP").tag("tcp")
                        Text("WebSocket").tag("ws")
                        Text("gRPC").tag("grpc")
                    }
                    
                    Picker("Безопасность", selection: $security) {
                        Text("None").tag("none")
                        Text("TLS").tag("tls")
                        Text("REALITY").tag("reality")
                    }
                }
                
                if security == "reality" {
                    Section("REALITY") {
                        TextField("Public Key", text: $publicKey)
                        TextField("Short ID", text: $shortId)
                        TextField("Server Name (SNI)", text: $serverName)
                        TextField("Fingerprint", text: $fingerprint)
                        TextField("Spider X", text: $spiderX)
                    }
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
            
            Divider()
            
            // Footer
            HStack {
                Spacer()
                
                Button("Сохранить") {
                    saveConfig()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isValid)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
        }
        .frame(width: 500, height: 600)
    }
    
    private var isValid: Bool {
        !name.isEmpty && !address.isEmpty && !uuid.isEmpty && Int(port) != nil
    }
    
    private func saveConfig() {
        guard let portInt = Int(port) else { return }
        
        var updatedConfig = config
        updatedConfig.name = name
        updatedConfig.address = address
        updatedConfig.port = portInt
        updatedConfig.uuid = uuid
        updatedConfig.network = network
        updatedConfig.security = security
        updatedConfig.publicKey = publicKey.isEmpty ? nil : publicKey
        updatedConfig.shortId = shortId.isEmpty ? nil : shortId
        updatedConfig.spiderX = spiderX.isEmpty ? nil : spiderX
        updatedConfig.serverName = serverName.isEmpty ? nil : serverName
        updatedConfig.fingerprint = fingerprint.isEmpty ? nil : fingerprint
        
        vpnManager.updateConfig(updatedConfig)
        dismiss()
    }
}


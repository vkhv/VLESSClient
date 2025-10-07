import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vpnManager: VPNManager
    @State private var showingAddConfig = false
    @State private var importURL = ""
    @State private var selectedTab = 0
    @State private var autoConnectEnabled = true
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with status
            VStack(spacing: 8) {
                HStack {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 12, height: 12)
                    
                    Text(vpnManager.status.displayText)
                        .font(.headline)
                    
                    Spacer()
                    
                    if case .connected = vpnManager.status {
                        Button("Отключить") {
                            vpnManager.disconnect()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.red)
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                
                if let config = vpnManager.currentConfig {
                    Text(config.name)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 8)
                }
            }
            
            Divider()
            
            // Tab selector
            Picker("", selection: $selectedTab) {
                Text("Подключения").tag(0)
                Text("Приложения").tag(1)
                Text("Логи").tag(2)
                Text("Справка").tag(3)
            }
            .pickerStyle(.segmented)
            .padding()
            
            // Auto-connect toggle
            HStack {
                Toggle("Автоподключение при запуске", isOn: $autoConnectEnabled)
                    .onChange(of: autoConnectEnabled) { newValue in
                        vpnManager.setAutoConnect(newValue)
                    }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
            
            // Content
            if selectedTab == 0 {
                configsView
            } else if selectedTab == 1 {
                AppsView()
            } else if selectedTab == 2 {
                logsView
            } else {
                HelpView()
            }
        }
    }
    
    private var configsView: some View {
        VStack(spacing: 0) {
            // Import section
            HStack {
                TextField("vless://...", text: $importURL)
                    .textFieldStyle(.roundedBorder)
                
                Button("Импорт") {
                    if vpnManager.importFromURL(importURL) {
                        importURL = ""
                    }
                }
                .disabled(importURL.isEmpty)
                
                Button(action: { showingAddConfig = true }) {
                    Image(systemName: "plus")
                }
            }
            .padding()
            
            Divider()
            
            // Configs list
            if vpnManager.configs.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "network.slash")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    
                    Text("Нет подключений")
                        .font(.headline)
                    
                    Text("Добавьте VLESS URL выше или создайте новое подключение")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(vpnManager.configs) { config in
                            ConfigRowView(config: config)
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showingAddConfig) {
            AddConfigView()
        }
    }
    
    private var logsView: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 4) {
                ForEach(vpnManager.logs, id: \.self) { log in
                    Text(log)
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(NSColor.textBackgroundColor))
    }
    
    private var statusColor: Color {
        switch vpnManager.status {
        case .connected: return .green
        case .connecting, .disconnecting: return .orange
        case .disconnected: return .gray
        case .error: return .red
        }
    }
}

struct ConfigRowView: View {
    let config: VLESSConfig
    @EnvironmentObject var vpnManager: VPNManager
    @State private var showingEdit = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(config.name)
                    .font(.headline)
                
                Text("\(config.address):\(config.port)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 8) {
                    Label(config.network.uppercased(), systemImage: "network")
                    Label(config.security.uppercased(), systemImage: "lock.shield")
                }
                .font(.caption2)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Button(action: { showingEdit = true }) {
                    Image(systemName: "pencil")
                }
                .buttonStyle(.borderless)
                
                Button(action: { vpnManager.deleteConfig(config) }) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .foregroundColor(.red)
                
                if case .connected = vpnManager.status,
                   vpnManager.currentConfig?.id == config.id {
                    Text("Активно")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.2))
                        .cornerRadius(4)
                } else {
                    Button("Подключить") {
                        vpnManager.connect(with: config)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
        .sheet(isPresented: $showingEdit) {
            EditConfigView(config: config)
        }
    }
}


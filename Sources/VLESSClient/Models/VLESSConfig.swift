import Foundation

struct VLESSConfig: Codable, Identifiable {
    let id: UUID
    var name: String
    var address: String
    var port: Int
    var uuid: String
    var flow: String?
    var encryption: String
    var network: String
    var security: String
    
    // REALITY specific parameters
    var publicKey: String?
    var shortId: String?
    var spiderX: String?
    var serverName: String?
    var fingerprint: String?
    
    init(id: UUID = UUID(),
         name: String = "New Connection",
         address: String = "",
         port: Int = 443,
         uuid: String = "",
         flow: String? = nil,
         encryption: String = "none",
         network: String = "tcp",
         security: String = "none",
         publicKey: String? = nil,
         shortId: String? = nil,
         spiderX: String? = nil,
         serverName: String? = nil,
         fingerprint: String? = nil) {
        self.id = id
        self.name = name
        self.address = address
        self.port = port
        self.uuid = uuid
        self.flow = flow
        self.encryption = encryption
        self.network = network
        self.security = security
        self.publicKey = publicKey
        self.shortId = shortId
        self.spiderX = spiderX
        self.serverName = serverName
        self.fingerprint = fingerprint
    }
    
    func toXrayConfig() -> [String: Any] {
        var outbound: [String: Any] = [
            "protocol": "vless",
            "settings": [
                "vnext": [
                    [
                        "address": address,
                        "port": port,
                        "users": [
                            [
                                "id": uuid,
                                "encryption": encryption,
                                "flow": flow ?? ""
                            ]
                        ]
                    ]
                ]
            ],
            "streamSettings": [
                "network": network,
                "security": security
            ]
        ]
        
        // Add REALITY settings if security is reality
        if security == "reality", let pbk = publicKey {
            var realitySettings: [String: Any] = [
                "serverName": serverName ?? "",
                "publicKey": pbk,
                "fingerprint": fingerprint ?? "chrome"
            ]
            
            if let sid = shortId {
                realitySettings["shortId"] = sid
            }
            
            if let spx = spiderX {
                realitySettings["spiderX"] = spx
            }
            
            var streamSettings = outbound["streamSettings"] as! [String: Any]
            streamSettings["realitySettings"] = realitySettings
            outbound["streamSettings"] = streamSettings
        }
        
        let config: [String: Any] = [
            "log": [
                "loglevel": "warning"
            ],
            "inbounds": [
                [
                    "port": 10808,
                    "protocol": "socks",
                    "settings": [
                        "auth": "noauth",
                        "udp": true
                    ],
                    "sniffing": [
                        "enabled": true,
                        "destOverride": ["http", "tls"]
                    ]
                ],
                [
                    "port": 10809,
                    "protocol": "http",
                    "settings": [:]
                ]
            ],
            "outbounds": [
                outbound,
                [
                    "protocol": "freedom",
                    "tag": "direct"
                ]
            ],
            "routing": [
                "domainStrategy": "IPIfNonMatch",
                "rules": [
                    [
                        "type": "field",
                        "ip": [
                            "geoip:private"
                        ],
                        "outboundTag": "direct"
                    ]
                ]
            ]
        ]
        
        return config
    }
}


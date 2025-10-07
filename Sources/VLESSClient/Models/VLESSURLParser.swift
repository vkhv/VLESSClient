import Foundation

class VLESSURLParser {
    static func parse(_ urlString: String) -> VLESSConfig? {
        guard urlString.hasPrefix("vless://") else {
            return nil
        }
        
        let cleanURL = urlString.replacingOccurrences(of: "vless://", with: "")
        
        // Split by # to get name/remark
        let parts = cleanURL.components(separatedBy: "#")
        let mainPart = parts[0]
        let name = parts.count > 1 ? parts[1].removingPercentEncoding ?? "VLESS" : "VLESS"
        
        // Split by @ to get UUID and server info
        let atParts = mainPart.components(separatedBy: "@")
        guard atParts.count == 2 else { return nil }
        
        let uuid = atParts[0]
        
        // Split server info by ? to get address:port and parameters
        let serverParts = atParts[1].components(separatedBy: "?")
        guard serverParts.count >= 1 else { return nil }
        
        // Parse address and port
        let addressPort = serverParts[0].components(separatedBy: ":")
        guard addressPort.count == 2,
              let port = Int(addressPort[1]) else { return nil }
        
        let address = addressPort[0]
        
        // Parse query parameters
        var params: [String: String] = [:]
        if serverParts.count > 1 {
            let queryString = serverParts[1]
            let queryItems = queryString.components(separatedBy: "&")
            for item in queryItems {
                let kv = item.components(separatedBy: "=")
                if kv.count == 2 {
                    params[kv[0]] = kv[1].removingPercentEncoding ?? kv[1]
                }
            }
        }
        
        return VLESSConfig(
            name: name,
            address: address,
            port: port,
            uuid: uuid,
            flow: params["flow"],
            encryption: params["encryption"] ?? "none",
            network: params["type"] ?? "tcp",
            security: params["security"] ?? "none",
            publicKey: params["pbk"],
            shortId: params["sid"],
            spiderX: params["spx"],
            serverName: params["sni"],
            fingerprint: params["fp"]
        )
    }
    
    static func encode(_ config: VLESSConfig) -> String {
        var urlString = "vless://\(config.uuid)@\(config.address):\(config.port)?"
        
        var params: [String] = []
        params.append("type=\(config.network)")
        params.append("security=\(config.security)")
        
        if let pbk = config.publicKey {
            params.append("pbk=\(pbk)")
        }
        if let fp = config.fingerprint {
            params.append("fp=\(fp)")
        }
        if let sni = config.serverName {
            params.append("sni=\(sni)")
        }
        if let sid = config.shortId {
            params.append("sid=\(sid)")
        }
        if let spx = config.spiderX {
            params.append("spx=\(spx.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? spx)")
        }
        if let flow = config.flow {
            params.append("flow=\(flow)")
        }
        
        urlString += params.joined(separator: "&")
        urlString += "#\(config.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? config.name)"
        
        return urlString
    }
}


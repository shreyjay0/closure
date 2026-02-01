import Foundation
import AppKit

class PermissionManager {
    static let shared = PermissionManager()
    
    private init() {}
    
    var hasFullDiskAccess: Bool {
        let fileManager = FileManager.default
        let home = fileManager.homeDirectoryForCurrentUser
        
        let probes = [
            home.appendingPathComponent("Library/Safari"),
            URL(fileURLWithPath: "/Library/Application Support/com.apple.TCC")
        ]
        
        for probe in probes {
            if (try? fileManager.contentsOfDirectory(at: probe, includingPropertiesForKeys: nil)) != nil {
                return true
            }
        }
        
        return false
    }
    
    func openFullDiskAccessSettings() {
        let urlString = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"
        if let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }
    }
}

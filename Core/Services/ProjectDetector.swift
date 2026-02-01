import Foundation

class ProjectDetector {
    static let shared = ProjectDetector()

    func detectType(at url: URL) -> ProjectType {
        let parentURL = url.deletingLastPathComponent()
        let folderName = url.lastPathComponent

        for type in ProjectType.allCases where type != .unknown {
            if type.cachePatterns.contains(folderName) {
                if let files = try? FileManager.default.contentsOfDirectory(atPath: parentURL.path) {
                    let fileSet = Set(files)
                    if !type.signatureFiles.intersection(fileSet).isEmpty {
                        return type
                    }
                }
            }
        }

        if folderName == "node_modules" { return .node }
        if folderName == "target" { return .rust }
        if folderName == ".anchor" { return .solana }
        if folderName == "venv" || folderName == ".venv" { return .python }

        return .unknown
    }

    func checkForKeypairs(in url: URL) -> Bool {
        let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles])
        
        while let fileURL = enumerator?.nextObject() as? URL {
            if fileURL.pathExtension == "json" {
                if let content = try? String(contentsOf: fileURL, encoding: .utf8) {
                    if content.contains("keypair") || (content.contains("[") && content.contains("]") && content.contains(",")) {
                        return true
                    }
                }
            }
        }
        return false
    }
}

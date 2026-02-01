import Foundation

actor FileScanner {
    private let fileManager = FileManager.default
    private let detector = ProjectDetector.shared

    private let ignoredPaths: Set<String> = [
        "/System",
        "/Volumes",
        "/dev",
        "/Network",
        "/cores",
        "/private/var/vm",
        "/private/var/db/diagnostics",
        "/private/var/db/uuidtext"
    ]

    func scan(paths: [URL], maxDepth: Int, excludePaths: Set<String>) -> AsyncStream<CacheFolder> {
        AsyncStream { continuation in
            let task = Task {
                for path in paths {
                    if Task.isCancelled { break }
                    do {
                        let combinedExclusions = excludePaths.union(ignoredPaths)
                        try await self.scanDirectory(at: path, currentDepth: 0, maxDepth: maxDepth, excludePaths: combinedExclusions) { folder in
                            continuation.yield(folder)
                        }
                    } catch {
                        print("Scan error for \(path.path): \(error)")
                    }
                }
                continuation.finish()
            }
            
            continuation.onTermination = { @Sendable _ in
                task.cancel()
            }
        }
    }

    private func scanDirectory(at url: URL, currentDepth: Int, maxDepth: Int, excludePaths: Set<String>, onFolderFound: @escaping (CacheFolder) -> Void) async throws {
        guard currentDepth <= maxDepth else { return }
        
        let path = url.path
        if excludePaths.contains(path) { return }
        for ignored in excludePaths {
            if path == ignored || path.hasPrefix(ignored + "/") {
                return
            }
        }
        
        let fileManager = FileManager.default
        let resourceKeys: [URLResourceKey] = [.isDirectoryKey, .nameKey, .contentModificationDateKey]
        
        let options: FileManager.DirectoryEnumerationOptions = [.skipsHiddenFiles, .skipsPackageDescendants]
        
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: resourceKeys, options: options) else {
            return
        }
        
        while let fileURL = enumerator.nextObject() as? URL {
            try Task.checkCancellation()
            
            let filePath = fileURL.path
            
            var shouldSkip = false
            for excluded in excludePaths {
                if filePath == excluded || filePath.hasPrefix(excluded + "/") {
                    shouldSkip = true
                    break
                }
            }
            
            if shouldSkip {
                enumerator.skipDescendants()
                continue
            }

            let resourceValues = try? fileURL.resourceValues(forKeys: Set(resourceKeys))
            guard resourceValues?.isDirectory == true else { continue }
            
            let type = detector.detectType(at: fileURL)
            
            if type != .unknown {
                let size = await calculateSize(at: fileURL)
                let date = resourceValues?.contentModificationDate ?? Date()
                let hasKeypairs = type == .solana ? detector.checkForKeypairs(in: fileURL) : false
                
                let folder = CacheFolder(url: fileURL, projectType: type, size: size, lastModified: date, hasKeypairs: hasKeypairs)
                onFolderFound(folder)
                enumerator.skipDescendants()
            }
            
            if enumerator.level > maxDepth {
                enumerator.skipDescendants()
            }
        }
    }

    func calculateSize(at url: URL) async -> Int64 {
        var totalSize: Int64 = 0
        let resourceKeys: [URLResourceKey] = [.fileSizeKey, .isDirectoryKey]
        
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: resourceKeys, options: [.skipsHiddenFiles]) else {
            return 0
        }
        
        while let fileURL = enumerator.nextObject() as? URL {
            guard let resourceValues = try? fileURL.resourceValues(forKeys: Set(resourceKeys)) else { continue }
            if resourceValues.isDirectory == false {
                totalSize += Int64(resourceValues.fileSize ?? 0)
            }
        }
        
        return totalSize
    }
}

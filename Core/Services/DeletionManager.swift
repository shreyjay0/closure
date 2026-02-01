import Foundation
import AppKit

actor DeletionManager {
    enum DeletionMethod {
        case trash, permanent
    }

    struct DeletionResult {
        let successCount: Int
        let failureCount: Int
        let spaceFreed: Int64
        let errors: [Error]
    }

    func delete(
        folders: [CacheFolder],
        method: DeletionMethod,
        progress: @escaping (String, Double) -> Void
    ) async throws -> DeletionResult {
        var successCount = 0
        var failureCount = 0
        var spaceFreed: Int64 = 0
        var errors: [Error] = []

        let total = Double(folders.count)
        
        for (index, folder) in folders.enumerated() {
            progress(folder.url.lastPathComponent, Double(index) / total)
            
            do {
                switch method {
                case .trash:
                    try await moveToTrash(url: folder.url)
                case .permanent:
                    try FileManager.default.removeItem(at: folder.url)
                }
                successCount += 1
                spaceFreed += folder.size
            } catch {
                failureCount += 1
                errors.append(error)
            }
        }
        
        progress("Complete", 1.0)
        return DeletionResult(successCount: successCount, failureCount: failureCount, spaceFreed: spaceFreed, errors: errors)
    }

    private func moveToTrash(url: URL) async throws {
        return try await withCheckedThrowingContinuation { continuation in
            NSWorkspace.shared.recycle([url]) { (newURLs, error) in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }
}

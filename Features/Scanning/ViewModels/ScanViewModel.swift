import SwiftUI
import Observation

@MainActor
class ScanViewModel: ObservableObject {
    @Published var folders: [CacheFolder] = []
    @Published var isScanning = false
    @Published var isDeleting = false
    @Published var scanProgress: Double = 0
    @Published var statusMessage = ""
    
    @Published var filterType: ProjectType? = nil
    @Published var searchText = ""
    @Published var sortOrder: SortOrder = .date
    @Published var maxDate: Date? = nil
    @Published var showFDAPrompt = false
    @Published var isFullDiskScanEnabled = false {
        didSet {
            // Disable scanning for 0.5s after mode switch to avoid UI race conditions
            isSwitchingMode = true
            Task {
                try? await Task.sleep(nanoseconds: 500_000_000)
                isSwitchingMode = false
            }
        }
    }
    @Published var isSwitchingMode = false
    
    enum SortOrder {
        case size, path, type, date
    }

    private let scanner = FileScanner()
    private let deletionManager = DeletionManager()
    private var scanTask: Task<Void, Never>?
    private var folderBuffer: [CacheFolder] = []
    private var lastUpdateDate = Date.distantPast
    private var hasPerformedInitialScan = false
    private var lastScanCancelledAt: Date?
    private let scanCooldownInterval: TimeInterval = 2

    static var defaultScanPaths: [URL] {
        let home = FileManager.default.homeDirectoryForCurrentUser
        return [
            home.appending(path: "Developer"),
            home.appending(path: "Documents")
        ]
    }

    func performInitialScanIfNeeded() async {
        guard !hasPerformedInitialScan, !isScanning else { return }
        hasPerformedInitialScan = true
        guard PermissionManager.shared.hasFullDiskAccess else {
            showFDAPrompt = true
            return
        }
        await startScan(paths: isFullDiskScanEnabled ? [URL(fileURLWithPath: "/")] : Self.defaultScanPaths)
    }

    var filteredFolders: [CacheFolder] {
        var filtered = folders
        
        if let filterType = filterType {
            filtered = filtered.filter { $0.projectType == filterType }
        }
        
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.url.path.localizedCaseInsensitiveContains(searchText) }
        }
        
        if let maxDate = maxDate {
            filtered = filtered.filter { $0.lastModified < maxDate }
        }
        
        switch sortOrder {
        case .size:
            filtered.sort { $0.size > $1.size }
        case .path:
            filtered.sort { $0.url.path < $1.url.path }
        case .type:
            filtered.sort { $0.projectType.rawValue < $1.projectType.rawValue }
        case .date:
            filtered.sort { $0.lastModified > $1.lastModified }
        }
        
        return filtered
    }

    var selectedFolders: [CacheFolder] {
        folders.filter { $0.isSelected }
    }

    var totalSpaceToFree: Int64 {
        selectedFolders.reduce(0) { $0 + $1.size }
    }

    var totalSpaceByEcosystem: [ProjectType: Int64] {
        var breakdown: [ProjectType: Int64] = [:]
        for folder in selectedFolders {
            breakdown[folder.projectType, default: 0] += folder.size
        }
        return breakdown
    }

    func startScan(paths: [URL]) async {
        if isScanning || isSwitchingMode { return }
        guard PermissionManager.shared.hasFullDiskAccess else {
            showFDAPrompt = true
            return
        }
        if let cancelledAt = lastScanCancelledAt, Date().timeIntervalSince(cancelledAt) < scanCooldownInterval {
            return
        }
        lastScanCancelledAt = nil
        scanTask?.cancel()

        isScanning = true
        statusMessage = "Scanning..."
        scanProgress = 0
        folders = []
        folderBuffer = []
        lastUpdateDate = Date()

        scanTask = Task {
            let stream = await scanner.scan(paths: paths, maxDepth: 10, excludePaths: [])

            for await folder in stream {
                if Task.isCancelled { break }
                self.bufferFolder(folder)
            }

            if !Task.isCancelled {
                await flushBuffer()
                StatisticsManager.shared.recordScan()
                statusMessage = "Scan complete. Found \(folders.count) folders."
            } else {
                lastScanCancelledAt = Date()
                statusMessage = "Scan cancelled."
            }

            isScanning = false
        }

        await scanTask?.value
    }

    func stopScan() {
        scanTask?.cancel()
        isScanning = false
        scanProgress = 0
        statusMessage = "Scan stopped."
    }

    private func bufferFolder(_ folder: CacheFolder) {
        folderBuffer.append(folder)
        
        let now = Date()
        if now.timeIntervalSince(lastUpdateDate) > 0.1 || folderBuffer.count >= 50 {
            Task { @MainActor in
                await flushBuffer()
            }
        }
    }

    private func flushBuffer() async {
        guard !folderBuffer.isEmpty else { return }
        
        let newFolders = folderBuffer
        folderBuffer = []
        lastUpdateDate = Date()
        
        folders.append(contentsOf: newFolders)
        statusMessage = "Found \(folders.count) folders..."
    }

    func deleteSelected(method: DeletionManager.DeletionMethod) async {
        let toDelete = selectedFolders
        guard !toDelete.isEmpty else { return }
        
        isDeleting = true
        statusMessage = "Deleting selected folders..."
        
        do {
            let result = try await deletionManager.delete(folders: toDelete, method: method) { msg, prog in
                Task { @MainActor in
                    self.statusMessage = "Deleting: \(msg)"
                    self.scanProgress = prog
                }
            }
            
            let deletedURLs = Set(toDelete.map { $0.url })
            folders.removeAll { deletedURLs.contains($0.url) }
            
            StatisticsManager.shared.recordDeletion(
                bytes: result.spaceFreed,
                count: result.successCount,
                ecosystemBreakdown: toDelete.reduce(into: [:]) { dict, folder in
                    dict[folder.projectType, default: 0] += folder.size
                }
            )
            
            statusMessage = "Successfully deleted \(result.successCount) folders. Freed \(FormattingHelpers.formatBytes(result.spaceFreed))."
        } catch {
            statusMessage = "Deletion failed: \(error.localizedDescription)"
        }
        
        isDeleting = false
        scanProgress = 0
    }

    func toggleSelection(for folder: CacheFolder) {
        objectWillChange.send()
        folder.isSelected.toggle()
    }

    func selectAll() {
        objectWillChange.send()
        filteredFolders.forEach { $0.isSelected = true }
    }

    func deselectAll() {
        objectWillChange.send()
        folders.forEach { $0.isSelected = false }
    }
}


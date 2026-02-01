import Foundation
import SwiftUI

class StatisticsManager: ObservableObject {
    static let shared = StatisticsManager()
    
    @Published private(set) var lifetimeCleanedBytes: Int64 = 0
    @Published private(set) var foldersDeleted: Int = 0
    @Published private(set) var lastScanDate: Date? = nil
    @Published private(set) var ecosystemCleanedBytes: [String: Int64] = [:]

    private let userDefaults = UserDefaults.standard
    private let lifetimeKey = "closure_lifetimeCleaned"
    private let foldersKey = "closure_foldersDeleted"
    private let scanDateKey = "closure_lastScanDate"
    private let ecosystemKey = "closure_ecosystemCleaned"

    private init() {
        self.lifetimeCleanedBytes = Int64(userDefaults.double(forKey: lifetimeKey))
        self.foldersDeleted = userDefaults.integer(forKey: foldersKey)
        self.lastScanDate = userDefaults.object(forKey: scanDateKey) as? Date
        self.ecosystemCleanedBytes = userDefaults.dictionary(forKey: ecosystemKey) as? [String: Int64] ?? [:]
    }
    
    @MainActor
    func recordDeletion(bytes: Int64, count: Int, ecosystemBreakdown: [ProjectType: Int64]) {
        lifetimeCleanedBytes += bytes
        foldersDeleted += count
        for (type, size) in ecosystemBreakdown {
            ecosystemCleanedBytes[type.rawValue, default: 0] += size
        }
        save()
    }
    
    @MainActor
    func recordScan() {
        lastScanDate = Date()
        save()
    }
    
    @MainActor
    func reset() {
        lifetimeCleanedBytes = 0
        foldersDeleted = 0
        lastScanDate = nil
        ecosystemCleanedBytes = [:]
        
        userDefaults.removeObject(forKey: lifetimeKey)
        userDefaults.removeObject(forKey: foldersKey)
        userDefaults.removeObject(forKey: scanDateKey)
        userDefaults.removeObject(forKey: ecosystemKey)
        userDefaults.synchronize()
    }
    
    private func save() {
        userDefaults.set(Double(lifetimeCleanedBytes), forKey: lifetimeKey)
        userDefaults.set(foldersDeleted, forKey: foldersKey)
        userDefaults.set(lastScanDate, forKey: scanDateKey)
        userDefaults.set(ecosystemCleanedBytes, forKey: ecosystemKey)
        userDefaults.synchronize()
    }
    
    var mostSpaceTakenEcosystem: (name: String, bytes: Int64)? {
        guard let maxEntry = ecosystemCleanedBytes.max(by: { $0.value < $1.value }) else { return nil }
        let type = ProjectType(rawValue: maxEntry.key) ?? .unknown
        return (name: type.displayName, bytes: maxEntry.value)
    }
}

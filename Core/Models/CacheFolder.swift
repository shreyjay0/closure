import Foundation

class CacheFolder: Identifiable, Hashable, ObservableObject {
    let id = UUID()
    let url: URL
    let projectType: ProjectType
    @Published var size: Int64
    var lastModified: Date
    @Published var isSelected: Bool = false
    var hasKeypairs: Bool = false

    init(url: URL, projectType: ProjectType, size: Int64, lastModified: Date, hasKeypairs: Bool = false) {
        self.url = url
        self.projectType = projectType
        self.size = size
        self.lastModified = lastModified
        self.hasKeypairs = hasKeypairs
    }

    static func == (lhs: CacheFolder, rhs: CacheFolder) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

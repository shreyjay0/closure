import SwiftUI

enum ProjectType: String, CaseIterable, Identifiable {
    case node
    case python
    case rust
    case go
    case php
    case ruby
    case java
    case flutter
    case solana
    case xcode
    case unknown

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .node: return "Node.js"
        case .python: return "Python"
        case .rust: return "Rust"
        case .go: return "Go"
        case .php: return "PHP"
        case .ruby: return "Ruby"
        case .java: return "Java/JVM"
        case .flutter: return "Flutter"
        case .solana: return "Solana"
        case .xcode: return "Xcode"
        case .unknown: return "Unknown"
        }
    }

    var accentColor: Color {
        switch self {
        case .node: return .green
        case .python: return .blue
        case .rust: return .orange
        case .go: return .cyan
        case .php: return .indigo
        case .ruby: return .red
        case .java: return .brown
        case .flutter: return .teal
        case .solana: return .purple
        case .xcode: return .blue
        case .unknown: return .gray
        }
    }

    var signatureFiles: Set<String> {
        switch self {
        case .node: return ["package.json", "yarn.lock", "package-lock.json", "pnpm-lock.yaml"]
        case .python: return ["requirements.txt", "pyproject.toml", "setup.py", "Pipfile"]
        case .rust: return ["Cargo.toml"]
        case .go: return ["go.mod"]
        case .php: return ["composer.json"]
        case .ruby: return ["Gemfile"]
        case .java: return ["build.gradle", "pom.xml", "build.gradle.kts"]
        case .flutter: return ["pubspec.yaml"]
        case .solana: return ["Anchor.toml"]
        case .xcode: return []
        case .unknown: return []
        }
    }

    var cachePatterns: Set<String> {
        switch self {
        case .node: return ["node_modules", ".next", ".nuxt", ".turbo", ".parcel-cache", "dist", "build", ".vercel", ".output"]
        case .python: return [".venv", "venv", "env", "__pycache__", ".mypy_cache", ".pytest_cache", ".tox", ".hypothesis", "dist", "build"]
        case .rust: return ["target"]
        case .go: return ["vendor"]
        case .php: return ["vendor"]
        case .ruby: return [".bundle", "vendor/bundle"]
        case .java: return [".gradle", "build", "target"]
        case .flutter: return [".dart_tool", "build"]
        case .solana: return [".anchor", "target"]
        case .xcode: return ["DerivedData", "Archives", "iOS DeviceSupport"]
        case .unknown: return []
        }
    }
}

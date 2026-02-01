// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "closure",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "closure", targets: ["closure"])
    ],
    targets: [
        .executableTarget(
            name: "closure",
            path: ".",
            exclude: ["test_env", "build.sh", "distribute.sh", "Package.swift", "README.md", ".gitignore", "closure.app", "closure.dmg"],
            sources: [
                "App",
                "Core",
                "Features",
                "UI",
                "Utils"
            ]
        )
    ]
)

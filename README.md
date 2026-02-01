# {closure}

A simple, native macOS application that scans, analyzes, and safely deletes development cache folders across all major ecosystems. Reclaim GBs of disk space hidden in your projects.

## Features

- **Multi-Ecosystem Support**: Automatically detects cache and build folders for Node.js, Python, Rust, Go, PHP, Ruby, Java/JVM, Flutter, Solana, and Xcode.
- **Real-Time Scanning**: Folders appear in the list as soon as they are discovered, providing immediate feedback.
- **Intelligent Detection**: Uses signature files (like `package.json` or `Cargo.toml`) to ensure only relevant cache folders are targeted.
- **Ecosystem Breakdown**: See exactly how much space each language or framework is consuming.
- **Safety First**:
  - **Trash by Default**: Items are moved to the Trash for easy recovery.
  - **Keypair Protection**: Scans Solana projects for private key files and warns you before deletion.
- **High Performance**: Built with Swift Concurrency and SwiftUI for a smooth, responsive experience with minimal CPU impact.
- **Universal Binary**: Runs natively on both Apple Silicon and Intel Macs.

## Installation

1. Download the latest **closure.dmg** from the releases page (or build it yourself).
2. Open the DMG and drag **closure** to your **Applications** folder.
3. Launch the app. On first launch, you may need to grant **Full Disk Access** in System Settings to allow scanning of developer directories.

## Usage

1. **Scan**: Click **Rescan** or select a specific ecosystem from the sidebar. **closure** scans `~/Developer` and `~/Documents` by default.
2. **Review**: Browse the list of detected folders. The list is sorted by **Last Modified** date by default.
3. **Select**: Use the checkboxes, **Select All**, or **Deselect All** to choose what to clean.
4. **Delete**: Click **Delete Selected**. You can choose to move items to the **Trash** (safer) or **Permanently Delete** (faster).

## Development

### Prerequisites

- macOS 13.0 or later
- Xcode 15+ (Swift 5.9+)

### Building from Source

Run the build script to compile the universal binary:
```bash
./build.sh
```

### Creating a Distribution DMG

To package the app for distribution:
```bash
./distribute.sh
```

## License

MIT

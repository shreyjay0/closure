import SwiftUI

struct FolderRowView: View {
    @ObservedObject var viewModel: ScanViewModel
    @ObservedObject var folder: CacheFolder
    
    var body: some View {
        HStack(spacing: 12) {
            Toggle("", isOn: Binding(
                get: { folder.isSelected },
                set: { _ in viewModel.toggleSelection(for: folder) }
            ))
                .labelsHidden()
                .controlSize(.small)
            
            Circle()
                .fill(folder.projectType.accentColor)
                .frame(width: 10, height: 10)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(folder.url.lastPathComponent)
                    .font(.body)
                    .fontWeight(.medium)
                HStack(spacing: 8) {
                    Text(shortenedPath(folder.url.path))
                    Text("•")
                    Text(FormattingHelpers.formatDate(folder.lastModified))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if folder.hasKeypairs {
                Image(systemName: "key.fill")
                    .foregroundStyle(.red)
                    .help("Security warning: This folder contains Solana keypairs")
            }
            
            Text(FormattingHelpers.formatBytes(folder.size))
                .font(.body.monospacedDigit())
                .foregroundStyle(.primary)
                .frame(width: 80, alignment: .trailing)
        }
        .padding(.vertical, 4)
    }
    
    private func shortenedPath(_ path: String) -> String {
        let home = URL.homeDirectory.path
        return path.replacingOccurrences(of: home, with: "~")
    }
}

import SwiftUI

struct ScanSummaryBar: View {
    @ObservedObject var viewModel: ScanViewModel
    @Binding var showingDeleteConfirmation: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            Divider()
            
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Ecosystem Breakdown")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.secondary)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(viewModel.totalSpaceByEcosystem.keys.sorted(by: { $0.rawValue < $1.rawValue })), id: \.self) { type in
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(type.accentColor)
                                    .frame(width: 6, height: 6)
                                Text("\(type.displayName):")
                                    .font(.caption2)
                                    .fontWeight(.medium)
                                Text(FormattingHelpers.formatBytes(viewModel.totalSpaceByEcosystem[type] ?? 0))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 12) {
                    VStack(alignment: .trailing) {
                        Text("Selected: \(viewModel.selectedFolders.count) folders")
                            .font(.headline)
                        Text("Space to free: \(FormattingHelpers.formatBytes(viewModel.totalSpaceToFree))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Label("Delete Selected", systemImage: "trash")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .padding()
            .background(.ultraThinMaterial)
        }
    }
}

import SwiftUI

struct ScanResultsView: View {
    @ObservedObject var viewModel: ScanViewModel
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        VStack(spacing: 0) {
            ScanToolbar(viewModel: viewModel)
            
            List {
                Section {
                    HStack(spacing: 16) {
                        Button("Select All") {
                            viewModel.selectAll()
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.blue)
                        
                        if !viewModel.selectedFolders.isEmpty {
                            Button("Deselect All") {
                                viewModel.deselectAll()
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.blue)
                        }
                        
                        Spacer()
                        
                        Text("\(viewModel.filteredFolders.count) folders found")
                            .foregroundStyle(.secondary)
                    }
                }
                
                ForEach(viewModel.filteredFolders) { folder in
                    FolderRowView(viewModel: viewModel, folder: folder)
                        .contextMenu {
                            Button("Reveal in Finder") {
                                NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: folder.url.path)
                            }
                            Button("Copy Path") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(folder.url.path, forType: .string)
                            }
                        }
                }
            }
            
            if !viewModel.selectedFolders.isEmpty {
                ScanSummaryBar(
                    viewModel: viewModel,
                    showingDeleteConfirmation: $showingDeleteConfirmation
                )
            }
        }
        .overlay(alignment: .bottom) {
            if viewModel.isScanning || viewModel.isDeleting {
                HStack(spacing: 16) {
                    if viewModel.isDeleting {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("Deleting Files...", systemImage: "trash.fill")
                                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                                    .foregroundStyle(.red)
                                Spacer()
                                Text("\(Int(viewModel.scanProgress * 100))%")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            
                            ProgressView(value: viewModel.scanProgress)
                                .progressViewStyle(.linear)
                                .tint(.red)
                                .frame(width: 300)
                            
                            Text(viewModel.statusMessage)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    } else {
                        ProgressView()
                            .controlSize(.regular)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(viewModel.statusMessage)
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                            Text(viewModel.isFullDiskScanEnabled ? "Full Disk Scan in progress..." : "Quick Scan in progress...")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(minWidth: 200, maxWidth: 350, alignment: .leading)
                        
                        Divider().frame(height: 24)
                        
                        Button(action: { viewModel.stopScan() }) {
                            HStack(spacing: 4) {
                                Image(systemName: "stop.fill")
                                Text("Stop")
                            }
                            .font(.system(.subheadline, design: .rounded, weight: .bold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.red.opacity(0.1))
                            .foregroundStyle(.red)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .help("Stop the current scan")
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(.white.opacity(0.2), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
                .padding(.bottom, 24)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.isScanning || viewModel.isDeleting)
        .confirmationDialog(
            "Are you sure you want to delete \(viewModel.selectedFolders.count) folders?",
            isPresented: $showingDeleteConfirmation,
            actions: {
                Button("Move to Trash", role: .none) {
                    Task { await viewModel.deleteSelected(method: .trash) }
                }
                Button("Permanently Delete", role: .destructive) {
                    Task { await viewModel.deleteSelected(method: .permanent) }
                }
                Button("Cancel", role: .cancel) {}
            },
            message: {
                Text("This will free up \(FormattingHelpers.formatBytes(viewModel.totalSpaceToFree)) of disk space. Permanent deletion cannot be undone.")
            }
        )
        .sheet(isPresented: $viewModel.showFDAPrompt) {
            FullDiskAccessPromptView()
        }
    }
}

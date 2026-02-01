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
        .overlay {
            if viewModel.isScanning || viewModel.isDeleting {
                ZStack {
                    Color.black.opacity(0.1)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        if viewModel.isDeleting {
                            VStack(spacing: 12) {
                                ProgressView(value: viewModel.scanProgress)
                                    .progressViewStyle(.linear)
                                    .frame(width: 240)
                                    .tint(.blue)
                                
                                Text(viewModel.statusMessage)
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                        } else {
                            VStack(spacing: 16) {
                                ProgressView()
                                    .controlSize(.large)
                                
                                Text(viewModel.statusMessage)
                                    .font(.system(.headline, design: .rounded))
                            }
                        }
                    }
                    .padding(32)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(.white.opacity(0.2), lineWidth: 0.5)
                    )
                    .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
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

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ScanViewModel()
    @State private var selectedSidebarItem: SidebarItem? = .all
    
    enum SidebarItem: Hashable {
        case all, settings, statistics
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedSidebarItem) {
                HStack(spacing: 12) {
                    Image(systemName: "folder.badge.minus")
                        .font(.system(size: 28))
                        .foregroundStyle(.blue.gradient)
                    
                    Text("closure")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                }
                .padding(.vertical, 12)
                .listRowSeparator(.hidden)

                Section("Scan") {
                    NavigationLink(value: SidebarItem.all) {
                        Label("All Results", systemImage: "macwindow.on.rectangle")
                    }
                }
                
                Section("Ecosystems") {
                    ForEach(ProjectType.allCases.filter { $0 != .unknown }, id: \.self) { type in
                        Button {
                            viewModel.filterType = type
                            selectedSidebarItem = .all
                        } label: {
                            Label(type.displayName, systemImage: "folder.fill")
                                .foregroundColor(type.accentColor)
                        }
                    }
                }
                
                Section("Tools") {
                    NavigationLink(value: SidebarItem.statistics) {
                        Label("Statistics", systemImage: "chart.bar.xaxis")
                    }
                    NavigationLink(value: SidebarItem.settings) {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
            }
            .listStyle(.sidebar)
            .navigationTitle("closure")
        } detail: {
            switch selectedSidebarItem {
            case .all:
                ScanResultsView(viewModel: viewModel)
            case .settings:
                SettingsView()
            case .statistics:
                StatisticsView()
            case .none:
                Text("Select an item")
            }
        }
        .task {
            await viewModel.performInitialScanIfNeeded()
        }
    }
}

extension URL {
    static var homeDirectory: URL {
        FileManager.default.homeDirectoryForCurrentUser
    }
}

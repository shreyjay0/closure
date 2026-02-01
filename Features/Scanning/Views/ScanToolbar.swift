import SwiftUI

struct ScanToolbar: View {
    @ObservedObject var viewModel: ScanViewModel
    @State private var showingDatePicker = false
    @State private var customDate = Date()
    
    var body: some View {
        HStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search paths...", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
            }
            .padding(6)
            .background(Color(.controlBackgroundColor).opacity(0.5))
            .cornerRadius(6)
            .frame(minWidth: 150, maxWidth: 250)
            
            Divider().frame(height: 20)
            
            Menu {
                Picker("Ecosystem", selection: $viewModel.filterType) {
                    Text("All Ecosystems").tag(Optional<ProjectType>.none)
                    Divider()
                    ForEach(ProjectType.allCases.filter { $0 != .unknown }, id: \.self) { type in
                        Text(type.displayName).tag(Optional(type))
                    }
                }
            } label: {
                Label(viewModel.filterType?.displayName ?? "All", systemImage: "line.3.horizontal.decrease.circle")
            }
            .menuStyle(.button)
            .frame(width: 130)
            
            Menu {
                Picker("Sort", selection: $viewModel.sortOrder) {
                    Label("Date Modified", systemImage: "calendar").tag(ScanViewModel.SortOrder.date)
                    Label("Size", systemImage: "arrow.up.arrow.down").tag(ScanViewModel.SortOrder.size)
                    Label("Path", systemImage: "text.alignleft").tag(ScanViewModel.SortOrder.path)
                    Label("Type", systemImage: "tag").tag(ScanViewModel.SortOrder.type)
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down")
            }
            .menuStyle(.button)
            .frame(width: 40)
            
            Menu {
                Button("All Time") { viewModel.maxDate = nil }
                Divider()
                Button("Older than 30 days") { 
                    viewModel.maxDate = Calendar.current.date(byAdding: .day, value: -30, to: Date()) 
                }
                Button("Older than 90 days") { 
                    viewModel.maxDate = Calendar.current.date(byAdding: .day, value: -90, to: Date()) 
                }
                Button("Older than 1 year") { 
                    viewModel.maxDate = Calendar.current.date(byAdding: .year, value: -1, to: Date()) 
                }
                Divider()
                Button("Custom Date...") { 
                    customDate = viewModel.maxDate ?? Date()
                    showingDatePicker = true 
                }
            } label: {
                Label(viewModel.maxDate == nil ? "Anytime" : viewModel.maxDate!.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
            }
            .menuStyle(.button)
            .frame(width: 120)
            .popover(isPresented: $showingDatePicker) {
                VStack(spacing: 12) {
                    Text("Select Cutoff Date")
                        .font(.headline)
                    
                    DatePicker("", selection: $customDate, in: ...Date(), displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                    
                    HStack {
                        Button("Cancel") {
                            showingDatePicker = false
                        }
                        .keyboardShortcut(.escape, modifiers: [])
                        
                        Spacer()
                        
                        Button("Apply") {
                            viewModel.maxDate = customDate
                            showingDatePicker = false
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding()
                .frame(width: 280)
            }
            
            Spacer()
            
            Divider().frame(height: 20)
            
            HStack(alignment: .center, spacing: 8) {
                Picker("Scan Mode", selection: $viewModel.isFullDiskScanEnabled) {
                    Text("Quick").tag(false)
                    Text("Full").tag(true)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 100)
                .controlSize(.regular)
                .disabled(viewModel.isScanning || viewModel.isSwitchingMode)
                
                if viewModel.isScanning {
                    Button(action: {
                        viewModel.stopScan()
                    }) {
                        Text("Stop")
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .controlSize(.regular)
                } else {
                    Button(action: {
                        let paths = viewModel.isFullDiskScanEnabled ? [URL(fileURLWithPath: "/")] : ScanViewModel.defaultScanPaths
                        Task { await viewModel.startScan(paths: paths) }
                    }) {
                        Text("Scan")
                            .fontWeight(.bold)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .controlSize(.regular)
                    .disabled(viewModel.isSwitchingMode)
                }
            }
            .fixedSize(horizontal: true, vertical: true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }
}

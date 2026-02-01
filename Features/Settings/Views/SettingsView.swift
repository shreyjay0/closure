import SwiftUI

struct SettingsView: View {
    @AppStorage("scanDepth") private var scanDepth = 10
    @AppStorage("useTrash") private var useTrash = true
    
    var body: some View {
        Form {
            Section("Scanning") {
                Stepper("Scan Depth: \(scanDepth)", value: $scanDepth, in: 1...20)
                Text("Higher depth means more thorough scans but slower performance.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Section("Deletion") {
                Toggle("Move to Trash (Safer)", isOn: $useTrash)
                Text("If disabled, files will be permanently deleted.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Section("History") {
                Button("Reset Lifetime Statistics", role: .destructive) {
                }
            }
            
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Text("closure")
                            .font(.headline)
                        Text("Version 1.1.1")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 8)
                .listRowBackground(Color.clear)
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
    }
}

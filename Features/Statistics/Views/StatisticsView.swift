import SwiftUI

struct StatisticsView: View {
    @ObservedObject var stats = StatisticsManager.shared
    @State private var showingResetConfirmation = false
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("Cleaning Statistics")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(role: .destructive) {
                    showingResetConfirmation = true
                } label: {
                    Label("Reset Stats", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)
            }
            .padding(.horizontal)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                StatCard(
                    title: "Lifetime Cleaned",
                    value: FormattingHelpers.formatBytes(stats.lifetimeCleanedBytes),
                    icon: "trash.fill",
                    color: .blue
                )
                
                StatCard(
                    title: "Folders Deleted",
                    value: "\(stats.foldersDeleted)",
                    icon: "folder.fill",
                    color: .green
                )
                
                StatCard(
                    title: "Last Scan",
                    value: stats.lastScanDate != nil ? FormattingHelpers.formatDate(stats.lastScanDate!) : "Never",
                    icon: "clock.fill",
                    color: .orange
                )
                
                if let mostSpace = stats.mostSpaceTakenEcosystem {
                    StatCard(
                        title: "Most Space Taken",
                        value: "\(mostSpace.name) (\(FormattingHelpers.formatBytes(mostSpace.bytes)))",
                        icon: "externaldrive.badge.person.iv",
                        color: .purple
                    )
                } else {
                    StatCard(
                        title: "Most Space Taken",
                        value: "None yet",
                        icon: "externaldrive.badge.person.iv",
                        color: .purple
                    )
                }
            }
            .padding()
            
            Spacer()
        }
        .padding()
        .navigationTitle("Statistics")
        .confirmationDialog(
            "Reset all statistics?",
            isPresented: $showingResetConfirmation,
            actions: {
                Button("Reset All", role: .destructive) {
                    stats.reset()
                }
                Button("Cancel", role: .cancel) {}
            },
            message: {
                Text("This will permanently clear your cleaning history statistics. This action cannot be undone.")
            }
        )
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .font(.title2)
                Spacer()
            }
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .windowBackgroundColor))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.secondary.opacity(0.1), lineWidth: 1)
        )
    }
}

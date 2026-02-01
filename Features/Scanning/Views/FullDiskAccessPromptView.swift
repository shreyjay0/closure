import SwiftUI

struct FullDiskAccessPromptView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 48))
                .foregroundStyle(.blue)
                .padding(.top, 20)
            
            VStack(spacing: 8) {
                Text("Full Disk Access Required")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("To scan your entire disk for cache files, Closure needs permission to access all files on your system.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            
            VStack(alignment: .leading, spacing: 12) {
                StepView(number: 1, text: "Click the 'Open Settings' button below.")
                StepView(number: 2, text: "Wait for System Settings to open to the 'Full Disk Access' pane.")
                StepView(number: 3, text: "Find 'Closure' in the list and toggle the switch to ON.")
                StepView(number: 4, text: "Important: You may need to restart Closure for changes to take effect.")
            }
            .padding(.horizontal, 30)
            
            VStack(spacing: 8) {
                Image(systemName: "info.circle")
                    .foregroundColor(.orange)
                Text("Note: macOS usually requires an app restart after granting Full Disk Access.")
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            
            Spacer()
            
            HStack(spacing: 16) {
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(.separatorColor).opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                
                Button("Check Status") {
                    if PermissionManager.shared.hasFullDiskAccess {
                        dismiss()
                    }
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(.separatorColor).opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Button("Open Settings") {
                    PermissionManager.shared.openFullDiskAccessSettings()
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                .background(Color.blue)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding(.bottom, 30)
        }
        .frame(width: 450, height: 500)
    }
}

struct StepView: View {
    let number: Int
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 20, height: 20)
                .background(Color.blue)
                .clipShape(Circle())
            
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    FullDiskAccessPromptView()
}

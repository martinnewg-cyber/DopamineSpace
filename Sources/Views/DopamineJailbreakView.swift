import SwiftUI

struct DopamineJailbreakView: View {
    @EnvironmentObject private var store: SpaceStore
    let onJailbreakCompleted: () -> Void

    @State private var isRunning = false
    @State private var progress: Double = 0
    @State private var logs: [String] = []

    private let steps = [
        "[*] Initializing Dopamine space environment...",
        "[+] Resolving kernel offsets (simulated sandbox)",
        "[+] Bypassing SPTM/PPL (space layer only)",
        "[+] Mounting virtual rootfs & /var/jb",
        "[+] Extracting Sileo package manager...",
        "[✓] Jailbreak complete — Sileo unlocked."
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(store.isJailbroken ? "Status: Jailbroken" : "Status: Jailed")
                        .font(.headline)
                    ProgressView(value: progress)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(Array(logs.enumerated()), id: \.offset) { _, line in
                            Text(line)
                                .font(.system(.caption, design: .monospaced))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding()
                }
                .background(Color.black)
                .foregroundColor(.green)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Button(action: runDopamine) {
                    Text(isRunning ? "Exploiting..." : (store.isJailbroken ? "Re-Jailbreak" : "Jailbreak"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .disabled(isRunning)
            }
            .padding()
            .navigationTitle("Dopamine")
        }
    }

    private func runDopamine() {
        isRunning = true
        progress = 0
        logs = []
        Task {
            for (idx, line) in steps.enumerated() {
                try? await Task.sleep(nanoseconds: 550_000_000)
                logs.append(line)
                progress = Double(idx + 1) / Double(steps.count)
            }
            store.isJailbroken = true
            isRunning = false
            onJailbreakCompleted()
        }
    }
}

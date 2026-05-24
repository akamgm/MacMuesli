import SwiftUI

struct SessionDetailView: View {
    let session: Session
    @State private var selectedTab = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text(session.displayTitle)
                    .font(.title2)
                    .fontWeight(.semibold)
                HStack(spacing: 12) {
                    Label(formatDate(session.startedAt), systemImage: "calendar")
                    Label(formatDuration(session.duration), systemImage: "clock")
                    if session.speakers > 1 {
                        Label("\(session.speakers) speakers", systemImage: "person.2")
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            .padding()

            Divider()

            // Tab bar
            Picker("View", selection: $selectedTab) {
                Text("Summary").tag(0)
                Text("Transcript").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)

            Divider()

            // Content
            ScrollView {
                Group {
                    if selectedTab == 0 {
                        summaryContent
                    } else {
                        transcriptContent
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    copyToClipboard()
                } label: {
                    Image(systemName: "doc.on.doc")
                }
                .help("Copy to clipboard")
            }
        }
    }

    // MARK: -

    private var summaryContent: some View {
        Group {
            if session.summary.isEmpty {
                Text(session.status == .done
                     ? "No summary available."
                     : "Processing…")
                    .foregroundColor(.secondary)
            } else {
                Text(session.summary)
                    .font(.body)
                    .lineSpacing(4)
            }
        }
    }

    private var transcriptContent: some View {
        Group {
            if session.transcript.isEmpty {
                Text(session.isProcessing ? "Transcribing…" : "No transcript.")
                    .foregroundColor(.secondary)
            } else {
                Text(session.transcript)
                    .font(.body)
                    .lineSpacing(6)
            }
        }
    }

    private func copyToClipboard() {
        let text = selectedTab == 0 ? session.summary : session.transcript
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    private func formatDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: d)
    }

    private func formatDuration(_ t: TimeInterval) -> String {
        guard t > 0 else { return "—" }
        let m = Int(t) / 60
        let s = Int(t) % 60
        return m > 0 ? "\(m)m \(s)s" : "\(s)s"
    }
}

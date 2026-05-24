import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: SessionStore
    @EnvironmentObject var controller: SessionController
    @State private var selectedSession: Session?

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detail
        }
        .onReceive(controller.$activeSession) { session in
            if let s = session, s.status == .done || s.status == .recording {
                selectedSession = s
            }
        }
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        List(selection: $selectedSession) {
            // Active session (if in progress)
            if let active = controller.activeSession, active.isProcessing {
                Section("Now") {
                    activeRow(active)
                        .tag(active)
                }
            }

            // Record button
            Section {
                HStack {
                    Spacer()
                    RecordButton(
                        phase: controller.phase,
                        duration: controller.recordingDuration,
                        onStart: { Task { await controller.startRecording() } },
                        onStop: { Task { await controller.stopRecording() } }
                    )
                    Spacer()
                }
                .listRowBackground(Color.clear)
            }

            // Past sessions
            if !store.sessions.filter({ !$0.isProcessing }).isEmpty {
                Section("Recordings") {
                    ForEach(store.sessions.filter { !$0.isProcessing }) { session in
                        sessionRow(session)
                            .tag(session)
                            .contextMenu {
                                Button("Delete", role: .destructive) {
                                    store.delete(session)
                                    if selectedSession?.id == session.id {
                                        selectedSession = nil
                                    }
                                }
                            }
                    }
                }
            }
        }
        .navigationTitle("MacMuesli")
        .frame(minWidth: 220)
    }

    // MARK: - Detail

    @ViewBuilder
    private var detail: some View {
        if let s = selectedSession, let current = store.sessions.first(where: { $0.id == s.id }) {
            SessionDetailView(session: current)
        } else if controller.phase == .transcribing || controller.phase == .summarising {
            VStack(spacing: 16) {
                ProgressView()
                Text(controller.phase == .transcribing ? "Transcribing…" : "Summarising…")
                    .foregroundColor(.secondary)
                if !controller.liveTranscript.isEmpty {
                    ScrollView {
                        Text(controller.liveTranscript)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Text("Select a recording or start a new one.")
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - Row helpers

    private func sessionRow(_ s: Session) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(s.displayTitle)
                .fontWeight(.medium)
                .lineLimit(1)
            Text(relativeDate(s.startedAt))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }

    private func activeRow(_ s: Session) -> some View {
        HStack {
            Circle().fill(.red).frame(width: 8, height: 8)
                .opacity(controller.phase == .recording ? 1 : 0)
            Text(controller.phase == .recording
                 ? "Recording…"
                 : controller.phase == .transcribing ? "Transcribing…" : "Summarising…")
                .foregroundColor(.secondary)
        }
    }

    private func relativeDate(_ d: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f.localizedString(for: d, relativeTo: Date())
    }
}

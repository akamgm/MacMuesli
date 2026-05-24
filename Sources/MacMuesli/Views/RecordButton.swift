import SwiftUI

struct RecordButton: View {
    let phase: SessionController.Phase
    let duration: TimeInterval
    let onStart: () -> Void
    let onStop: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Button {
                switch phase {
                case .idle, .done: onStart()
                case .recording: onStop()
                default: break
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(buttonColor)
                        .frame(width: 64, height: 64)
                    buttonIcon
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .disabled(!isInteractive)
            .scaleEffect(phase == .recording ? 1.08 : 1.0)
            .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true),
                       value: phase == .recording)

            Text(statusLabel)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    // MARK: -

    private var isInteractive: Bool {
        phase == .idle || phase == .recording || phase == .done
    }

    private var buttonColor: Color {
        switch phase {
        case .recording: return .red
        case .transcribing, .summarising: return .gray
        default: return .accentColor
        }
    }

    private var buttonIcon: some View {
        Group {
            switch phase {
            case .recording:
                Image(systemName: "stop.fill")
            case .transcribing, .summarising:
                ProgressView()
                    .progressViewStyle(.circular)
                    .scaleEffect(0.8)
            default:
                Image(systemName: "mic.fill")
            }
        }
    }

    private var statusLabel: String {
        switch phase {
        case .idle: return "Ready"
        case .recording: return formatDuration(duration)
        case .transcribing: return "Transcribing…"
        case .summarising: return "Summarising…"
        case .done: return "Done"
        }
    }

    private func formatDuration(_ t: TimeInterval) -> String {
        let m = Int(t) / 60
        let s = Int(t) % 60
        return String(format: "%d:%02d", m, s)
    }
}

import Foundation
import SwiftUI

/// Coordinates recording → transcription → summarisation for a single session.
/// This is the main "business logic" object — views observe it.
@MainActor
final class SessionController: ObservableObject {
    @Published private(set) var activeSession: Session?
    @Published private(set) var phase: Phase = .idle
    @Published var liveTranscript: String = ""
    @Published var errorMessage: String?

    enum Phase: Equatable {
        case idle
        case recording
        case transcribing
        case summarising
        case done
    }

    private let store: SessionStore
    private let recorder = RecordingService()
    private let transcriber = TranscriptionService()
    private let summariser = SummarizationService()

    var recordingDuration: TimeInterval { recorder.duration }
    var isRecording: Bool { recorder.isRecording }

    init(store: SessionStore) {
        self.store = store
    }

    // MARK: - Record

    func startRecording() async {
        guard phase == .idle else { return }

        // Request mic access if needed
        guard await RecordingService.requestMicrophoneAccess() else {
            errorMessage = "Microphone access denied. Grant access in System Settings → Privacy."
            return
        }

        let slug = Session.makeSlug()
        var session = Session(slug: slug, status: .recording)
        store.add(session)
        activeSession = session
        phase = .recording
        liveTranscript = ""
        errorMessage = nil

        do {
            try recorder.start(to: store.audioDirectory(), slug: slug)
        } catch {
            phase = .idle
            errorMessage = "Could not start recording: \(error.localizedDescription)"
        }

        // Update active session with audio path
        session.audioPath = store.audioDirectory().appendingPathComponent("\(slug).m4a").path
        store.update(session)
        activeSession = session
    }

    func stopRecording() async {
        guard phase == .recording, let result = recorder.stop() else { return }

        var session = activeSession ?? Session(slug: Session.makeSlug())
        session.duration = result.duration
        session.status = .transcribing
        store.update(session)
        activeSession = session
        phase = .transcribing

        await transcribeAndSummarise(session: session, audioURL: result.url)
    }

    // MARK: - Process

    private func transcribeAndSummarise(session: Session, audioURL: URL) async {
        var s = session

        // Transcribe
        do {
            let transcript = try await transcriber.transcribe(url: audioURL) { [weak self] partial in
                Task { @MainActor [weak self] in
                    self?.liveTranscript = partial
                }
            }
            s.transcript = transcript
            s.status = .summarising
            store.update(s)
            activeSession = s
            phase = .summarising
        } catch {
            s.status = .failed
            store.update(s)
            activeSession = s
            phase = .idle
            errorMessage = "Transcription failed: \(error.localizedDescription)"
            return
        }

        // Summarise
        do {
            let summary = try await summariser.summarise(transcript: s.transcript)
            s.title = summary.title
            s.summary = summary.summary
            s.speakers = summary.speakers
            s.status = .done
            store.update(s)
            activeSession = s
        } catch {
            // Summary failure is non-fatal — keep the transcript
            s.title = "Untitled"
            s.status = .done
            store.update(s)
            activeSession = s
        }

        phase = .done
        // Return to idle after a beat so views can show "Done" briefly
        try? await Task.sleep(nanoseconds: 1_500_000_000)
        if phase == .done { phase = .idle }
    }

    // MARK: - Cancel / reset

    func cancel() {
        if recorder.isRecording { _ = recorder.stop() }
        if let s = activeSession {
            var failed = s
            failed.status = .failed
            store.update(failed)
        }
        activeSession = nil
        phase = .idle
        liveTranscript = ""
    }
}

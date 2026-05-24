import AVFoundation
import Foundation

/// Manages microphone capture → .m4a file via AVAudioRecorder.
@MainActor
final class RecordingService: ObservableObject {
    @Published private(set) var isRecording = false
    @Published private(set) var duration: TimeInterval = 0

    private var recorder: AVAudioRecorder?
    private var outputURL: URL?
    private var startTime: Date?
    private var timer: Timer?

    // MARK: - Public API

    /// Start recording. Returns the output URL on success.
    @discardableResult
    func start(to directory: URL, slug: String) throws -> URL {
        let url = directory.appendingPathComponent("\(slug).m4a")

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
        ]

        recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder?.record()

        outputURL = url
        isRecording = true
        startTime = Date()
        duration = 0

        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, let start = self.startTime else { return }
                self.duration = Date().timeIntervalSince(start)
            }
        }

        return url
    }

    /// Stop recording. Returns (url, duration) on success.
    func stop() -> (url: URL, duration: TimeInterval)? {
        guard isRecording, let recorder, let url = outputURL else { return nil }

        let elapsed = startTime.map { Date().timeIntervalSince($0) } ?? 0
        recorder.stop()
        timer?.invalidate()
        timer = nil

        isRecording = false
        duration = 0
        startTime = nil
        self.recorder = nil
        self.outputURL = nil

        return (url, elapsed)
    }

    // MARK: - Permission

    static func requestMicrophoneAccess() async -> Bool {
        await withCheckedContinuation { continuation in
            AVCaptureDevice.requestAccess(for: .audio) { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    static var hasMicrophoneAccess: Bool {
        AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
    }
}

import Foundation
import WhisperKit

/// Wraps WhisperKit for local transcription.
/// Model is loaded lazily on first use and reused across calls.
actor TranscriptionService {
    private var whisper: WhisperKit?
    private var loadedModel: String?

    // Default model — fast enough on M-series for good UX; swap to "large-v3" for max quality
    static let defaultModel = "openai_whisper-base.en"

    // MARK: - Transcribe

    /// Transcribe an audio file. Calls `onProgress` with partial segments as they arrive.
    func transcribe(
        url: URL,
        model: String = TranscriptionService.defaultModel,
        onProgress: @escaping (String) -> Void = { _ in }
    ) async throws -> String {
        let kit = try await loadWhisper(model: model)

        let results = try await kit.transcribe(audioPath: url.path) { progress in
            onProgress(progress.text)
            return nil  // nil = continue transcribing
        }

        return results.map { $0.text }.joined(separator: " ").trimmingCharacters(in: .whitespaces)
    }

    // MARK: - Model management

    func preload(model: String = TranscriptionService.defaultModel) async throws {
        _ = try await loadWhisper(model: model)
    }

    private func loadWhisper(model: String) async throws -> WhisperKit {
        if let w = whisper, loadedModel == model { return w }

        let config = WhisperKitConfig(model: model)
        let kit = try await WhisperKit(config)
        whisper = kit
        loadedModel = model
        return kit
    }
}

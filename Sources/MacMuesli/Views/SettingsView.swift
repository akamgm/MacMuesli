import SwiftUI

struct SettingsView: View {
    @AppStorage("anthropicApiKey") private var apiKey = ""
    @AppStorage("whisperModel") private var whisperModel = TranscriptionService.defaultModel

    private let availableModels = [
        "openai_whisper-base.en",
        "openai_whisper-small.en",
        "openai_whisper-medium.en",
        "openai_whisper-large-v3",
    ]

    var body: some View {
        Form {
            Section("Transcription") {
                Picker("Whisper model", selection: $whisperModel) {
                    ForEach(availableModels, id: \.self) { model in
                        Text(model).tag(model)
                    }
                }
                Text("Larger models are more accurate but slower to load. base.en is a good default on M-series Macs.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("Summarization") {
                SecureField("Anthropic API key", text: $apiKey)
                    .textContentType(.password)
                Text("Optional. If empty, transcripts are saved but not summarised.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 440, height: 280)
        .navigationTitle("Settings")
    }
}

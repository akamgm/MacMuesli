import Foundation

/// A single recorded and transcribed session.
struct Session: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var slug: String            // "2026-05-24_16-30-00" — used as filename stem
    var title: String
    var transcript: String
    var summary: String
    var speakers: Int
    var duration: TimeInterval
    var startedAt: Date
    var audioPath: String?      // absolute path to .m4a
    var status: SessionStatus

    enum SessionStatus: String, Codable {
        case recording
        case transcribing
        case summarising
        case done
        case failed
    }

    init(
        id: UUID = UUID(),
        slug: String,
        title: String = "",
        transcript: String = "",
        summary: String = "",
        speakers: Int = 1,
        duration: TimeInterval = 0,
        startedAt: Date = Date(),
        audioPath: String? = nil,
        status: SessionStatus = .recording
    ) {
        self.id = id
        self.slug = slug
        self.title = title
        self.transcript = transcript
        self.summary = summary
        self.speakers = speakers
        self.duration = duration
        self.startedAt = startedAt
        self.audioPath = audioPath
        self.status = status
    }
}

extension Session {
    static func makeSlug(from date: Date = Date()) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: date)
    }

    var displayTitle: String {
        title.isEmpty ? slug : title
    }

    var isProcessing: Bool {
        status == .recording || status == .transcribing || status == .summarising
    }
}

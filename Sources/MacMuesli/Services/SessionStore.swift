import Foundation

/// Persists sessions as JSON files under ~/Library/Application Support/MacMuesli/sessions/.
@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var sessions: [Session] = []

    private let dir: URL

    init() {
        let base = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MacMuesli/sessions", isDirectory: true)
        self.dir = base
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        load()
    }

    // MARK: - CRUD

    func add(_ session: Session) {
        sessions.insert(session, at: 0)
        save(session)
    }

    func update(_ session: Session) {
        if let i = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[i] = session
        } else {
            sessions.insert(session, at: 0)
        }
        save(session)
    }

    func delete(_ session: Session) {
        sessions.removeAll { $0.id == session.id }
        let url = dir.appendingPathComponent("\(session.slug).json")
        try? FileManager.default.removeItem(at: url)
        if let path = session.audioPath {
            try? FileManager.default.removeItem(atPath: path)
        }
    }

    // MARK: - Persistence

    private func load() {
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: [.contentModificationDateKey]
        ) else { return }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let loaded: [Session] = files
            .filter { $0.pathExtension == "json" }
            .compactMap { url in
                guard let data = try? Data(contentsOf: url) else { return nil }
                return try? decoder.decode(Session.self, from: data)
            }
            .sorted { $0.startedAt > $1.startedAt }

        sessions = loaded
    }

    private func save(_ session: Session) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(session) else { return }
        let url = dir.appendingPathComponent("\(session.slug).json")
        try? data.write(to: url, options: .atomic)
    }

    // MARK: - Audio dir

    func audioDirectory() -> URL {
        let url = dir.deletingLastPathComponent().appendingPathComponent("audio", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}

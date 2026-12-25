import Foundation

/// A journal in a file, one JSON object per line.
///
/// On iOS the file is unreadable while the device is locked, so nothing can be approved then either.
public actor FileJournal: Journal {
    private static let newline = UInt8(ascii: "\n")

    private let url: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(url: URL) {
        self.url = url
        encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .millisecondsSince1970
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
    }

    public func record(_ entry: JournalEntry) throws {
        let line = try encoder.encode(entry) + [Self.newline]
        try createFileIfNeeded()
        let file = try FileHandle(forUpdating: url)
        defer { try? file.close() }
        let needsNewline = try endsInsideLine(file)
        try file.write(contentsOf: needsNewline ? [Self.newline] + line : line)
        try file.synchronize()
    }

    /// Everything that was recorded. A line cut short by a crash is skipped.
    public func entries() throws -> [JournalEntry] {
        guard FileManager.default.fileExists(atPath: url.path) else {
            return []
        }
        return try Data(contentsOf: url)
            .split(separator: Self.newline)
            .compactMap { try? decoder.decode(JournalEntry.self, from: $0) }
    }

    private func createFileIfNeeded() throws {
        guard !FileManager.default.fileExists(atPath: url.path) else {
            return
        }
        #if os(iOS) || os(visionOS)
        try Data().write(to: url, options: [.withoutOverwriting, .completeFileProtection])
        #else
        try Data().write(to: url, options: .withoutOverwriting)
        #endif
    }

    /// Leaves the file at its end, ready for the next line.
    private func endsInsideLine(_ file: FileHandle) throws -> Bool {
        let end = try file.seekToEnd()
        guard end > 0 else {
            return false
        }
        try file.seek(toOffset: end - 1)
        return try file.read(upToCount: 1) != Data([Self.newline])
    }
}

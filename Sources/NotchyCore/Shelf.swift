import Foundation

/// A file or folder parked on the Shelf. Notchy keeps a link (path + bookmark), never a copy,
/// so the original stays where it is and nothing piles up on disk.
public struct TrayItem: Codable, Equatable, Sendable, Identifiable {
    public let id: UUID
    public var path: String
    /// Plain bookmark (no security scope: that throws outside the sandbox). Follows renames
    /// and moves on the same volume.
    public var bookmark: Data?
    public var name: String
    public var isFolder: Bool
    public var addedAt: Date
    public var pinned: Bool

    public init(id: UUID = UUID(), path: String, bookmark: Data?, name: String, isFolder: Bool,
                addedAt: Date, pinned: Bool = false) {
        self.id = id
        self.path = path
        self.bookmark = bookmark
        self.name = name
        self.isFolder = isFolder
        self.addedAt = addedAt
        self.pinned = pinned
    }
}

/// The Shelf's tray: newest first, one entry per path, unpinned items expire.
public struct TrayStore: Equatable, Sendable {
    public static let maxItems = 40
    /// Unpinned items leave after a day (parking, not storage).
    public static let lifetime: TimeInterval = 24 * 60 * 60

    public private(set) var items: [TrayItem] = []

    public init(items: [TrayItem] = []) { self.items = items }

    /// Adds `new` (newest first). A path already on the tray moves to the front, keeping its pin.
    /// Over `maxItems`, the oldest unpinned items go. Returns how many were added or moved.
    @discardableResult
    public mutating func add(_ new: [TrayItem]) -> Int {
        var added = 0
        for item in new.reversed() {
            var item = item
            if let i = items.firstIndex(where: { $0.path == item.path }) {
                item.pinned = items[i].pinned
                items.remove(at: i)
            }
            items.insert(item, at: 0)
            added += 1
        }
        while items.count > Self.maxItems, let i = items.lastIndex(where: { !$0.pinned }) {
            items.remove(at: i)
        }
        return added
    }

    public mutating func remove(id: UUID) { items.removeAll { $0.id == id } }

    /// Clear keeps pinned items.
    public mutating func clear() { items.removeAll { !$0.pinned } }

    public mutating func togglePin(id: UUID) {
        if let i = items.firstIndex(where: { $0.id == id }) { items[i].pinned.toggle() }
    }

    /// Drops unpinned items older than `lifetime`. Returns true when something changed.
    @discardableResult
    public mutating func prune(now: Date) -> Bool {
        let before = items.count
        items.removeAll { !$0.pinned && now.timeIntervalSince($0.addedAt) > Self.lifetime }
        return items.count != before
    }

    public func encoded() -> Data {
        let e = JSONEncoder()
        e.outputFormatting = [.sortedKeys]
        e.dateEncodingStrategy = .secondsSince1970
        return (try? e.encode(items)) ?? Data("[]".utf8)
    }

    /// Decodes item by item, so one bad entry never empties the tray.
    public static func decode(_ data: Data) -> TrayStore {
        guard let raw = try? JSONSerialization.jsonObject(with: data) as? [Any] else { return TrayStore() }
        let d = JSONDecoder()
        d.dateDecodingStrategy = .secondsSince1970
        let items = raw.compactMap { obj -> TrayItem? in
            guard let data = try? JSONSerialization.data(withJSONObject: obj) else { return nil }
            return try? d.decode(TrayItem.self, from: data)
        }
        return TrayStore(items: items)
    }
}

/// Screenshot and screen-recording extensions the Shelf shows (the marker xattr decides).
public func isScreenshotExtension(_ ext: String) -> Bool {
    ["png", "jpg", "jpeg", "heic", "tiff", "mov", "mp4"].contains(ext.lowercased())
}

/// Folders to watch for screenshots: the `com.apple.screencapture` location (if set), then the
/// Desktop (the default, and where files land when that setting points somewhere stale).
public func screenshotFolders(location: String?, home: String) -> [String] {
    var out: [String] = []
    if let loc = location?.trimmingCharacters(in: .whitespaces), !loc.isEmpty {
        let expanded = loc.hasPrefix("~") ? home + loc.dropFirst() : loc
        out.append((expanded as NSString).standardizingPath)
    }
    let desktop = ((home as NSString).appendingPathComponent("Desktop") as NSString).standardizingPath
    if !out.contains(desktop) { out.append(desktop) }
    return out
}

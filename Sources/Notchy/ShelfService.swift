import AppKit
import Combine
import NotchyCore

/// The Shelf tab's data: the tray (files/folders parked by drag and drop, kept as links in
/// Application Support/Notchy/tray.json) and the most recent screenshots.
@MainActor
final class ShelfService: ObservableObject {
    enum Access: Equatable { case unknown, ok, denied }

    nonisolated static let screenshotCount = 8

    @Published fileprivate(set) var tray: TrayStore
    @Published fileprivate(set) var screenshots: [URL] = []
    @Published fileprivate(set) var access: Access = .unknown
    /// A drag out of the Shelf is in progress: the panel must stay open until it ends, or the
    /// drag source disappears mid-drag.
    @Published var dragging = false

    private let file: URL
    private var watchers: [DispatchSourceFileSystemObject] = []
    fileprivate var started = false
    private var rescanWork: DispatchWorkItem?
    private let scanQueue = DispatchQueue(label: "notchy.shelf.scan", qos: .utility)

    init(file: URL? = nil) {
#if NOTCHY_CAPTURE
        // Capture build: never touch the real tray.
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("NotchyCaptureShelf", isDirectory: true)
#else
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Notchy", isDirectory: true)
#endif
        self.file = file ?? dir.appendingPathComponent("tray.json")
        var store = (try? Data(contentsOf: self.file)).map(TrayStore.decode) ?? TrayStore()
        store.prune(now: Date())
        tray = store
    }

    // MARK: Tray

    /// Parks `urls` (files or folders) on the tray as links. Returns how many were added.
    @discardableResult
    func add(_ urls: [URL]) -> Int {
        let now = Date()
        let items: [TrayItem] = urls.filter(\.isFileURL).map { url in
            let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory ?? false
            return TrayItem(path: url.path, bookmark: try? url.bookmarkData(options: []),
                            name: FileManager.default.displayName(atPath: url.path), isFolder: isDir,
                            addedAt: now)
        }
        guard !items.isEmpty else { return 0 }
        let n = tray.add(items)
        save()
        return n
    }

    func remove(_ item: TrayItem) { tray.remove(id: item.id); save() }
    func togglePin(_ item: TrayItem) { tray.togglePin(id: item.id); save() }
    func clear() { tray.clear(); save() }

    /// Removes expired items (called when the tab shows).
    func prune() { if tray.prune(now: Date()) { save() } }

    /// Where the item is now: its bookmark follows renames and moves; nil when it's gone.
    func url(for item: TrayItem) -> URL? {
        if let data = item.bookmark {
            var stale = false
            // Never mounts an offline share (a resolve could hang on it).
            if let u = try? URL(resolvingBookmarkData: data, options: [.withoutUI, .withoutMounting],
                                relativeTo: nil, bookmarkDataIsStale: &stale),
               FileManager.default.fileExists(atPath: u.path) {
                return u
            }
        }
        return FileManager.default.fileExists(atPath: item.path) ? URL(fileURLWithPath: item.path) : nil
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
            try tray.encoded().write(to: file, options: .atomic)
        } catch {
            notchyLog.error("Shelf: save failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: Screenshots

    /// Starts watching the screenshot folders (first time the tab shows). Reading the Desktop
    /// is what asks for "Files and Folders" access, so it never happens before the user opens
    /// the Shelf.
    func startScreenshots() {
        guard !started else { return }
        started = true
        let location = UserDefaults(suiteName: "com.apple.screencapture")?.string(forKey: "location")
        for path in screenshotFolders(location: location, home: NSHomeDirectory()) {
            let fd = open(path, O_EVTONLY)
            guard fd >= 0 else { continue }
            let src = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: .write, queue: .main)
            src.setEventHandler { [weak self] in MainActor.assumeIsolated { self?.scheduleRescan() } }
            src.setCancelHandler { close(fd) }
            src.resume()
            watchers.append(src)
        }
        rescan()
    }

    /// A screenshot is still being written when its folder changes: wait before reading.
    private func scheduleRescan() {
        rescanWork?.cancel()
        let w = DispatchWorkItem { [weak self] in MainActor.assumeIsolated { self?.rescan() } }
        rescanWork = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: w)
    }

    func rescan() {
        let location = UserDefaults(suiteName: "com.apple.screencapture")?.string(forKey: "location")
        let folders = screenshotFolders(location: location, home: NSHomeDirectory())
        scanQueue.async { [weak self] in
            let (urls, denied) = Self.scan(folders)
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    guard let self else { return }
                    if self.screenshots != urls { self.screenshots = urls }
                    let a: Access = denied && urls.isEmpty ? .denied : .ok
                    if self.access != a { self.access = a }
                }
            }
        }
    }

    /// Newest screenshots/recordings in `folders`, marked by macOS (the name is localised and
    /// user-changeable, so it is never matched). `denied`: the Desktop listing was refused.
    nonisolated private static func scan(_ folders: [String]) -> ([URL], Bool) {
        var found: [(URL, Date)] = []
        var denied = false
        let keys: [URLResourceKey] = [.creationDateKey, .isRegularFileKey]
        for folder in folders {
            let dir = URL(fileURLWithPath: folder, isDirectory: true)
            let list: [URL]
            do {
                list = try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: keys,
                                                                   options: [.skipsHiddenFiles])
            } catch {
                let code = (error as NSError).code
                if code == NSFileReadNoPermissionError { denied = true }
                continue
            }
            for u in list where isScreenshotExtension(u.pathExtension) && isScreenCapture(u) {
                let date = (try? u.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? .distantPast
                found.append((u, date))
            }
        }
        var seen = Set<String>()
        let urls = found.sorted { $0.1 > $1.1 }.map(\.0).filter { seen.insert($0.path).inserted }
        return (Array(urls.prefix(screenshotCount)), denied)
    }

    nonisolated private static func isScreenCapture(_ url: URL) -> Bool {
        getxattr(url.path, "com.apple.metadata:kMDItemIsScreenCapture", nil, 0, 0, 0) > 0
    }
}

#if NOTCHY_CAPTURE
extension ShelfService {
    /// Capture build: demo screenshots and tray (files written to a scratch folder), never the
    /// user's Desktop.
    func captureDemo(screenshots shots: [URL], tray urls: [URL]) {
        started = true
        screenshots = shots
        access = .ok
        tray = TrayStore()
        add(urls)
    }
}
#endif

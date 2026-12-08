import Foundation
import NotchyCore

func runShelfChecks() {
    let t0 = Date(timeIntervalSince1970: 1_000_000)
    func item(_ p: String, at: Date = t0, pinned: Bool = false) -> TrayItem {
        TrayItem(path: p, bookmark: nil, name: (p as NSString).lastPathComponent, isFolder: false,
                 addedAt: at, pinned: pinned)
    }
    var s = TrayStore()
    s.add([item("/a"), item("/b")])
    check("shelf.addNewestFirstKeepsDropOrder", s.items.map(\.path) == ["/a", "/b"])
    s.add([item("/c")])
    check("shelf.newestFirst", s.items.map(\.path) == ["/c", "/a", "/b"])
    s.togglePin(id: s.items[2].id)
    s.add([item("/b")])
    check("shelf.dedupeMovesToFrontKeepsPin", s.items.map(\.path) == ["/b", "/c", "/a"] && s.items[0].pinned)
    s.clear()
    check("shelf.clearKeepsPinned", s.items.map(\.path) == ["/b"])

    var cap = TrayStore()
    cap.add([item("/pinned", pinned: true)])
    cap.add((0..<TrayStore.maxItems).map { item("/f\($0)") })
    check("shelf.capDropsOldestUnpinned", cap.items.count == TrayStore.maxItems
          && cap.items.contains { $0.path == "/pinned" } && !cap.items.contains { $0.path == "/f\(TrayStore.maxItems - 1)" })

    var exp = TrayStore(items: [item("/old", at: t0), item("/keep", at: t0, pinned: true),
                                item("/new", at: t0.addingTimeInterval(TrayStore.lifetime))])
    let changed = exp.prune(now: t0.addingTimeInterval(TrayStore.lifetime + 1))
    check("shelf.expiryKeepsPinnedAndFresh", changed && exp.items.map(\.path) == ["/keep", "/new"])
    check("shelf.pruneNoChange", !exp.prune(now: t0))

    let round = TrayStore.decode(exp.encoded())
    check("shelf.jsonRoundTrip", round == exp)
    let mixed = Data(#"[{"bad":1},{"id":"\#(UUID().uuidString)","path":"/x","name":"x","isFolder":true,"addedAt":5,"pinned":false}]"#.utf8)
    let m = TrayStore.decode(mixed)
    check("shelf.decodeSkipsBadEntries", m.items.count == 1 && m.items[0].path == "/x" && m.items[0].isFolder)
    check("shelf.decodeGarbage", TrayStore.decode(Data("nope".utf8)).items.isEmpty)

    check("shelf.screenshotExt", isScreenshotExtension("PNG") && isScreenshotExtension("mov") && !isScreenshotExtension("pdf"))
    check("shelf.foldersDefault", screenshotFolders(location: nil, home: "/Users/u") == ["/Users/u/Desktop"])
    check("shelf.foldersTilde", screenshotFolders(location: "~/Pictures/Shots", home: "/Users/u")
          == ["/Users/u/Pictures/Shots", "/Users/u/Desktop"])
    check("shelf.foldersSameAsDesktop", screenshotFolders(location: "~/Desktop/", home: "/Users/u") == ["/Users/u/Desktop"])

    // A tab added later (absent from the saved order) is switched on for existing users.
    let old = Data(#"{"tabOrder":["music","claude","alerts","calendar"],"enabledTabs":["music","alerts"]}"#.utf8)
    let decoded = try? JSONDecoder().decode(NotchySettings.self, from: old)
    check("shelf.newTabEnabledForOldSettings", decoded?.enabledTabs == [.music, .alerts, .shelf]
          && decoded?.tabOrder.last == .shelf)
    let now = Data(#"{"tabOrder":["music","claude","alerts","calendar","shelf"],"enabledTabs":["music"]}"#.utf8)
    check("shelf.userDisabledStaysOff", (try? JSONDecoder().decode(NotchySettings.self, from: now))?.enabledTabs == [.music])
}

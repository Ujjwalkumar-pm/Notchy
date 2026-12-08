import AppKit
import SwiftUI
import QuickLookThumbnailing
import NotchyCore

/// Shelf tab: recent screenshots (newest first) over the tray of parked files. Everything can
/// be dragged out (always as a copy, never moving the original) or clicked to open.
struct ShelfTab: View {
    @ObservedObject var shelf: ShelfService
    let live: Bool

    static let shotHeight: CGFloat = 56
    static let tileSize: CGFloat = 40
    static let tileWidth: CGFloat = 66
    static let trayRowHeight: CGFloat = 68

    var body: some View {
        VStack(alignment: .leading, spacing: Palette.Space.sectionGap) {
            header("Screenshots", trailing: nil)
            screenshotsRow
            header("Tray", trailing: shelf.tray.items.contains { !$0.pinned } ? ("Clear", { shelf.clear() }) : nil)
            trayBody
        }
        .onAppear {
            guard live else { return }
            shelf.prune()
            shelf.startScreenshots()
        }
    }

    private func header(_ title: String, trailing: (String, () -> Void)?) -> some View {
        HStack {
            Text(title.uppercased())
                .font(Palette.TypeScale.caption)
                .tracking(0.4)
                .foregroundStyle(Palette.panelSecondary)
            Spacer(minLength: 8)
            if let trailing {
                Button { if live { trailing.1() } } label: {
                    Text(trailing.0)
                        .font(Palette.TypeScale.meta.weight(.medium))
                        .foregroundStyle(Color.white.opacity(0.85))
                        .padding(.horizontal, 10)
                        .frame(height: 22)
                        .background(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .help("Remove everything except pinned items")
                .accessibilityLabel("Clear the tray")
            }
        }
    }

    // MARK: Screenshots

    @ViewBuilder private var screenshotsRow: some View {
        if shelf.access == .denied {
            HStack(spacing: 10) {
                Image(systemName: "lock.fill").font(.system(size: 12)).foregroundStyle(Palette.panelSecondary)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Allow Desktop access").font(Palette.TypeScale.secondary.weight(.medium)).foregroundColor(.white)
                    Text("Screenshots are saved there").font(Palette.TypeScale.meta).foregroundStyle(Palette.panelSecondary)
                }
                Spacer(minLength: 8)
                Button { if live { openFilesPrivacy() } } label: { Text("Open Settings…").whitePill() }
                    .buttonStyle(.plain)
            }
            .frame(height: Self.shotHeight)
        } else if shelf.screenshots.isEmpty {
            Text(shelf.access == .unknown ? "Looking for screenshots…" : "No screenshots yet. Press ⇧⌘4 to take one.")
                .font(Palette.TypeScale.meta)
                .foregroundStyle(Palette.panelSecondary)
                .frame(maxWidth: .infinity, minHeight: Self.shotHeight, alignment: .center)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.panelPill.opacity(0.5)))
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(shelf.screenshots, id: \.self) { url in
                        ScreenshotThumb(url: url, height: Self.shotHeight, live: live, shelf: shelf)
                    }
                }
            }
            .frame(height: Self.shotHeight)
        }
    }

    // MARK: Tray

    @ViewBuilder private var trayBody: some View {
        let items = shelf.tray.items
        if items.isEmpty {
            VStack(spacing: 6) {
                Image(systemName: "tray.and.arrow.down")
                    .font(.system(size: 18))
                    .foregroundStyle(Palette.panelSecondary.opacity(0.8))
                Text("Drop files, images or folders on the notch")
                    .font(Palette.TypeScale.meta)
                    .foregroundStyle(Palette.panelSecondary)
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.16), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            )
            .accessibilityElement(children: .combine)
        } else {
            // One scrolling row keeps the Shelf as short as the other tabs.
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(items) { item in TrayTile(item: item, shelf: shelf, live: live).frame(width: Self.tileWidth) }
                }
            }
            .frame(height: Self.trayRowHeight)
        }
    }

    private func openFilesPrivacy() {
        if let u = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_FilesAndFolders") {
            NSWorkspace.shared.open(u)
        }
    }
}

// MARK: - Items

private struct ScreenshotThumb: View {
    let url: URL
    let height: CGFloat
    let live: Bool
    let shelf: ShelfService
    @State private var hover = false

    var body: some View {
        Thumbnail(url: url, size: CGSize(width: height * 1.6, height: height))
            .frame(width: height * 1.6, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(Color.white.opacity(hover ? 0.5 : 0.12), lineWidth: 1))
            .overlay {
                if live { DragOutSource(urls: { [url] }, shelf: shelf, menu: { menu(for: url) }) }
            }
            .onHover { hover = $0 }
            .help(url.lastPathComponent)
            .accessibilityElement()
            .accessibilityLabel("Screenshot \(url.deletingPathExtension().lastPathComponent)")
            .accessibilityAction(named: "Open") { NSWorkspace.shared.open(url) }
    }

    private func menu(for url: URL) -> NSMenu {
        let m = NSMenu()
        m.addItem(ClosureMenuItem("Open") { NSWorkspace.shared.open(url) })
        m.addItem(ClosureMenuItem("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([url]) })
        m.addItem(ClosureMenuItem("Keep on Tray") { shelf.add([url]) })
        return m
    }
}

private struct TrayTile: View {
    let item: TrayItem
    @ObservedObject var shelf: ShelfService
    let live: Bool
    @State private var hover = false

    var body: some View {
        let url = shelf.url(for: item)
        VStack(spacing: 5) {
            ZStack(alignment: .topTrailing) {
                Group {
                    if let url { Thumbnail(url: url, size: CGSize(width: ShelfTab.tileSize, height: ShelfTab.tileSize), icon: true) }
                    else { Image(systemName: "questionmark.folder").font(.system(size: 20)).foregroundStyle(Palette.panelSecondary) }
                }
                .frame(width: ShelfTab.tileSize, height: ShelfTab.tileSize)
                .opacity(url == nil ? 0.5 : 1)
                if item.pinned {
                    Image(systemName: "pin.fill").font(.system(size: 8, weight: .bold)).foregroundColor(.white)
                        .padding(3).background(Circle().fill(Palette.accent)).offset(x: 6, y: -4)
                }
            }
            Text(url == nil ? "Missing" : item.name)
                .font(.system(size: 10))
                .foregroundStyle(url == nil ? Palette.panelSecondary : ThemedColor(.white))
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .frame(maxWidth: .infinity, minHeight: ShelfTab.trayRowHeight)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(Color.white.opacity(hover ? 0.08 : 0)))
        .overlay {
            if live, let url { DragOutSource(urls: { [url] }, shelf: shelf, menu: { menu(url) }) }
        }
        .overlay(alignment: .topTrailing) {
            if hover && live {
                Button { shelf.remove(item) } label: {
                    Image(systemName: "xmark").font(.system(size: 8, weight: .bold)).foregroundColor(.white)
                        .frame(width: 16, height: 16).background(Circle().fill(Color(white: 0.3)))
                }
                .buttonStyle(.plain)
                .offset(x: 2, y: -2)
                .accessibilityLabel("Remove \(item.name)")
            }
        }
        .onHover { hover = $0 }
        .help(url?.path ?? "\(item.path) (moved or deleted)")
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(url == nil ? "\(item.name), missing" : item.name)
        .accessibilityAction(named: "Remove") { shelf.remove(item) }
    }

    private func menu(_ url: URL) -> NSMenu {
        let m = NSMenu()
        m.addItem(ClosureMenuItem("Open") { NSWorkspace.shared.open(url) })
        m.addItem(ClosureMenuItem("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([url]) })
        m.addItem(ClosureMenuItem(item.pinned ? "Unpin" : "Pin (keep after 24 h)") { shelf.togglePin(item) })
        m.addItem(.separator())
        m.addItem(ClosureMenuItem("Remove from Tray") { shelf.remove(item) })
        return m
    }
}

// MARK: - Thumbnails

/// Quick Look thumbnail (or the Finder icon with `icon`), cached by path + size.
struct Thumbnail: View {
    let url: URL
    let size: CGSize
    var icon = false
    @State private var image: NSImage?
    @Environment(\.displayScale) private var scale

    private static let cache = NSCache<NSString, NSImage>()

    var body: some View {
        Group {
            if let image {
                Image(nsImage: image).resizable().aspectRatio(contentMode: icon ? .fit : .fill)
            } else {
                Image(nsImage: NSWorkspace.shared.icon(forFile: url.path)).resizable().aspectRatio(contentMode: .fit)
            }
        }
        .task(id: url) { await load() }
    }

    private func load() async {
        let key = "\(url.path)|\(Int(size.width))x\(Int(size.height))|\(icon)" as NSString
        if let hit = Self.cache.object(forKey: key) { image = hit; return }
        let req = QLThumbnailGenerator.Request(fileAt: url, size: size, scale: max(scale, 1),
                                               representationTypes: icon ? .icon : .thumbnail)
        if let rep = try? await QLThumbnailGenerator.shared.generateBestRepresentation(for: req) {
            Self.cache.setObject(rep.nsImage, forKey: key)
            image = rep.nsImage
        }
    }
}

// MARK: - Drag out

/// Transparent AppKit layer over an item: drag starts a file drag (copy only outside Notchy),
/// a click opens the file, a right-click shows `menu`. While a drag runs, `shelf.dragging`
/// keeps the panel open so the source view isn't torn down mid-drag.
struct DragOutSource: NSViewRepresentable {
    let urls: () -> [URL]
    let shelf: ShelfService
    let menu: () -> NSMenu

    func makeNSView(context: Context) -> DragOutView {
        let v = DragOutView()
        v.urls = urls; v.shelf = shelf; v.menuProvider = menu
        return v
    }

    func updateNSView(_ v: DragOutView, context: Context) {
        v.urls = urls; v.shelf = shelf; v.menuProvider = menu
    }

    final class DragOutView: NSView, NSDraggingSource {
        var urls: () -> [URL] = { [] }
        weak var shelf: ShelfService?
        var menuProvider: () -> NSMenu = { NSMenu() }
        private var downAt: NSPoint?
        private var dragged = false

        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

        override func mouseDown(with event: NSEvent) {
            downAt = event.locationInWindow
            dragged = false
        }

        override func mouseDragged(with event: NSEvent) {
            guard !dragged, let start = downAt else { return }
            let p = event.locationInWindow
            guard hypot(p.x - start.x, p.y - start.y) > 4 else { return }
            dragged = true
            let items: [NSDraggingItem] = urls().map { url in
                let item = NSDraggingItem(pasteboardWriter: url as NSURL)
                let icon = NSWorkspace.shared.icon(forFile: url.path)
                icon.size = NSSize(width: 48, height: 48)
                let at = convert(event.locationInWindow, from: nil)
                item.setDraggingFrame(NSRect(x: at.x - 24, y: at.y - 24, width: 48, height: 48), contents: icon)
                return item
            }
            guard !items.isEmpty else { return }
            shelf?.dragging = true
            beginDraggingSession(with: items, event: event, source: self)
        }

        override func mouseUp(with event: NSEvent) {
            if !dragged, event.clickCount >= 1 { urls().forEach { NSWorkspace.shared.open($0) } }
            downAt = nil
        }

        override func rightMouseDown(with event: NSEvent) {
            NSMenu.popUpContextMenu(menuProvider(), with: event, for: self)
        }

        func draggingSession(_ session: NSDraggingSession,
                             sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
            // Never .move outside Notchy: Finder would silently move the user's original.
            .copy
        }

        func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint,
                             operation: NSDragOperation) {
            shelf?.dragging = false
        }
    }
}

/// NSMenuItem that runs a closure.
final class ClosureMenuItem: NSMenuItem {
    private let run: () -> Void
    init(_ title: String, _ run: @escaping () -> Void) {
        self.run = run
        super.init(title: title, action: #selector(fire), keyEquivalent: "")
        target = self
    }
    required init(coder: NSCoder) { fatalError("not used") }
    @objc private func fire() { run() }
}

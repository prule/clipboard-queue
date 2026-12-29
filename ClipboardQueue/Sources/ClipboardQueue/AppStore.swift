import AppKit
import Combine
import SwiftUI

/// Owns the lists, the queue cursor, and the system clipboard.
@MainActor
final class AppStore: ObservableObject {

    static let shared = AppStore()

    @Published var lists: [ClipList] = []
    @Published var selectedListID: UUID?

    /// Whether the queue is driving the clipboard. Parked when the user copies
    /// something of their own, or when a non-looping list runs out.
    @Published var running: Bool = true {
        didSet { if running { parkReason = nil } }
    }

    enum ParkReason { case outsideCopy, endOfList }

    /// Why the queue parked, so the status bar can say which of the two happened.
    @Published private(set) var parkReason: ParkReason?

    /// Appends anything copied outside the app to the active list.
    @Published var captureOnCopy: Bool = false

    @Published var accent: Accent = .blue { didSet { persistSettings() } }
    @Published var endBehaviour: EndBehaviour = .stop { didSet { persistSettings() } }
    @Published var density: Density = .comfortable { didSet { persistSettings() } }

    /// Set when the lists file could not be read at launch.
    private(set) var loadFailure: LoadFailure?

    /// Whether what's on disk is older than `lists`, because it can't be written.
    @Published private(set) var listsUnsaved = false

    private let persistence: Persistence
    private let pasteboard: NSPasteboard
    private let defaults: UserDefaults

    private var pasteboardWatcher: Timer?
    private var lastChangeCount: Int
    /// The string we most recently put on the pasteboard, so we can tell our
    /// own writes apart from the user's copies.
    private var ownedText: String?

    var accentColor: Color { Color(hex: accent.hex) }

    // MARK: - Lifecycle

    /// The defaults are the real app's. Tests pass a temporary save file, a
    /// private pasteboard and a scratch defaults suite so they never touch the
    /// user's lists or clipboard, and drive `pollPasteboard()` themselves.
    init(
        persistence: Persistence = .standard,
        pasteboard: NSPasteboard = .general,
        defaults: UserDefaults = .standard,
        watchPasteboard: Bool = true
    ) {
        self.persistence = persistence
        self.pasteboard = pasteboard
        self.defaults = defaults
        self.lastChangeCount = pasteboard.changeCount
        loadSettings()
        do {
            if let saved = try persistence.loadLists() {
                lists = saved
            } else {
                lists = Seed.lists()
                persistLists()
            }
        } catch {
            loadFailure = persistence.setAsideLists(after: error)
            lists = Seed.lists()
            persistLists()
        }
        selectedListID = lists.first?.id
        if watchPasteboard { startWatchingPasteboard() }
        if running { writeCurrentToPasteboard() }
    }

    // MARK: - Derived state

    var activeList: ClipList? {
        guard let id = selectedListID else { return lists.first }
        return lists.first { $0.id == id } ?? lists.first
    }

    private var activeIndex: Int? {
        guard let id = activeList?.id else { return nil }
        return lists.firstIndex { $0.id == id }
    }

    var cursor: Int { activeList?.cursor ?? 0 }
    var itemCount: Int { activeList?.items.count ?? 0 }

    var currentText: String {
        guard let l = activeList, l.items.indices.contains(l.cursor) else { return "— empty list —" }
        return l.items[l.cursor].text
    }

    var nextText: String {
        guard let l = activeList, !l.items.isEmpty else { return "— empty list —" }
        let n = l.cursor + 1
        if n < l.items.count { return l.items[n].text }
        return endBehaviour == .loop ? l.items[0].text : "— end of list —"
    }

    var counter: String { "\(min(cursor + 1, itemCount)) of \(itemCount)" }
    var counterShort: String { "\(min(cursor + 1, itemCount))/\(itemCount)" }

    var progress: Double {
        guard itemCount > 0 else { return 0 }
        return Double(cursor + 1) / Double(itemCount)
    }

    var primaryButtonLabel: String { running ? "Next item" : "Resume" }

    var endBehaviourNote: String {
        endBehaviour == .loop ? "Loops back to item 01 at the end" : "Stops at the end of the list"
    }

    /// Left of the status bar: the app never watches for ⌘V, so this reports
    /// whether the queue currently owns the clipboard and, if not, why. Lists
    /// that aren't being saved matter more than either.
    var statusNote: String {
        guard !listsUnsaved else { return "Not saved — changes will be lost when you quit" }
        guard !running else { return "Queue holds the clipboard" }
        return parkReason == .endOfList ? "Finished — end of list" : "Parked — you copied something else"
    }

    var clipboardCaption: String { listsUnsaved ? "Clipboard · not saved" : "Clipboard" }

    var isLive: Bool { running }

    // MARK: - Queue control

    func togglePaste() {
        if running {
            advance()
        } else {
            running = true
            writeCurrentToPasteboard()
        }
    }

    /// Advance one item, honouring the end-of-list behaviour.
    func advance() {
        guard let idx = activeIndex, !lists[idx].items.isEmpty else { return }
        let next = lists[idx].cursor + 1
        if next >= lists[idx].items.count {
            if endBehaviour == .loop {
                lists[idx].cursor = 0
            } else {
                lists[idx].cursor = lists[idx].items.count - 1
                running = false
                parkReason = .endOfList
                persistLists()
                return
            }
        } else {
            lists[idx].cursor = next
        }
        running = true
        persistLists()
        writeCurrentToPasteboard()
    }

    func back() {
        guard let idx = activeIndex, !lists[idx].items.isEmpty else { return }
        lists[idx].cursor = max(0, lists[idx].cursor - 1)
        running = true
        persistLists()
        writeCurrentToPasteboard()
    }

    func reset() {
        guard let idx = activeIndex else { return }
        lists[idx].cursor = 0
        running = true
        persistLists()
        writeCurrentToPasteboard()
    }

    /// Clicking a row in the list puts that item on the clipboard.
    func jump(to index: Int) {
        guard let idx = activeIndex, lists[idx].items.indices.contains(index) else { return }
        lists[idx].cursor = index
        running = true
        persistLists()
        writeCurrentToPasteboard()
    }

    func select(list: ClipList) {
        selectedListID = list.id
        running = true
        writeCurrentToPasteboard()
    }

    // MARK: - List editing

    func newList() {
        var name = "New list"
        var n = 2
        while lists.contains(where: { $0.name == name }) {
            name = "New list \(n)"
            n += 1
        }
        let list = ClipList(name: name, items: [])
        lists.append(list)
        selectedListID = list.id
        persistLists()
    }

    func rename(list id: UUID, to name: String) {
        guard let i = lists.firstIndex(where: { $0.id == id }) else { return }
        lists[i].name = name.isEmpty ? lists[i].name : name
        persistLists()
    }

    func delete(list id: UUID) {
        lists.removeAll { $0.id == id }
        if selectedListID == id { selectedListID = lists.first?.id }
        persistLists()
        writeCurrentToPasteboard()
    }

    /// Replaces the active list's items from a newline-separated block of text.
    func replaceItems(with text: String) {
        guard let idx = activeIndex else { return }
        let lines =
            text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        lists[idx].items = lines.map { QueueItem(text: $0) }
        lists[idx].cursor = min(lists[idx].cursor, max(0, lines.count - 1))
        persistLists()
        writeCurrentToPasteboard()
    }

    var activeItemsAsText: String {
        (activeList?.items ?? []).map(\.text).joined(separator: "\n")
    }

    // MARK: - Pasteboard

    func writeCurrentToPasteboard() {
        guard running, let l = activeList, l.items.indices.contains(l.cursor) else { return }
        let text = l.items[l.cursor].text
        let pb = pasteboard
        pb.clearContents()
        pb.setString(text, forType: .string)
        ownedText = text
        lastChangeCount = pb.changeCount
    }

    private func startWatchingPasteboard() {
        pasteboardWatcher = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.pollPasteboard() }
        }
    }

    /// A change we didn't make means the user copied something: park the queue
    /// (keeping our place) rather than fighting them for the clipboard.
    func pollPasteboard() {
        let pb = pasteboard
        guard pb.changeCount != lastChangeCount else { return }
        lastChangeCount = pb.changeCount
        let text = pb.string(forType: .string)
        guard let text, text != ownedText else { return }

        if captureOnCopy, let idx = activeIndex {
            lists[idx].items.append(QueueItem(text: text))
            persistLists()
        }
        running = false
        parkReason = .outsideCopy
    }

    // MARK: - Persistence

    private func persistLists() {
        // The unreadable file is still in place: saving would overwrite it.
        if let loadFailure, !loadFailure.renamed {
            listsUnsaved = true
            return
        }
        do {
            try persistence.saveLists(lists)
            listsUnsaved = false
        } catch {
            NSLog("%@", "ClipboardQueue: failed to save \(persistence.url.path): \(error)")
            listsUnsaved = true
        }
    }

    private func persistSettings() {
        let d = defaults
        d.set(accent.rawValue, forKey: "accent")
        d.set(endBehaviour.rawValue, forKey: "endBehaviour")
        d.set(density.rawValue, forKey: "density")
    }

    private func loadSettings() {
        // Read everything before assigning: each property's didSet saves all
        // three, so assigning one first would overwrite the others' saved
        // values with defaults before they were read.
        let d = defaults
        let a = d.string(forKey: "accent").flatMap(Accent.init(rawValue:))
        let e = d.string(forKey: "endBehaviour").flatMap(EndBehaviour.init(rawValue:))
        let s = d.string(forKey: "density").flatMap(Density.init(rawValue:))
        if let a { accent = a }
        if let e { endBehaviour = e }
        if let s { density = s }
    }
}

/// A lists file that could not be read at launch, and what became of it.
struct LoadFailure {
    let reason: String
    /// Where the file is now.
    let file: URL
    /// False when it could not be renamed, so it is still at its own path.
    let renamed: Bool

    var explanation: String {
        renamed
            ? "\(reason)\n\nYour file was kept as \(file.path). Clipboard Queue has started with the starter list."
            : "\(reason)\n\nYour file was left in place at \(file.path). Changes won't be saved until you repair or move it and reopen Clipboard Queue."
    }
}

struct Persistence {
    /// Directory holding `lists.json`; created on the first save.
    let directory: URL

    /// `~/.clipboardqueue/lists.json`, the only location the app itself uses.
    static let standard = Persistence(
        directory: FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".clipboardqueue", isDirectory: true))

    var url: URL { directory.appendingPathComponent("lists.json") }

    /// Returns `nil` only when there is no file; throws when there is one that can't be read.
    func loadLists() throws -> [ClipList]? {
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch CocoaError.fileReadNoSuchFile {
            return nil
        }
        return try JSONDecoder().decode([ClipList].self, from: data)
    }

    func saveLists(_ lists: [ClipList]) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder().encode(lists).write(to: url, options: .atomic)
    }

    /// Renames an unreadable `lists.json` to the first free `lists.unreadable` name,
    /// so that saving can't overwrite it.
    func setAsideLists(after error: any Error) -> LoadFailure {
        let reason = error.localizedDescription
        var number = 1
        while true {
            let suffix = number == 1 ? "" : "-\(number)"
            let target = directory.appendingPathComponent("lists.unreadable\(suffix).json")
            do {
                try FileManager.default.moveItem(at: url, to: target)
                return LoadFailure(reason: reason, file: target, renamed: true)
            } catch CocoaError.fileWriteFileExists {
                number += 1
            } catch {
                NSLog("%@", "ClipboardQueue: failed to rename \(url.path): \(error)")
                return LoadFailure(reason: reason, file: url, renamed: false)
            }
        }
    }
}

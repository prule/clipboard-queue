import AppKit
import Foundation

@testable import ClipboardQueue

/// An `AppStore` wired to a temporary save file, a private pasteboard and a
/// scratch defaults suite, so tests never touch the user's real lists,
/// clipboard or settings. Call `cleanUp()` (usually via `defer`) when done.
@MainActor
struct Harness {
    let directory: URL
    let pasteboard: NSPasteboard
    let defaults: UserDefaults
    let suiteName: String

    var persistence: Persistence { Persistence(directory: directory) }

    init() {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ClipboardQueueTests-\(UUID().uuidString)", isDirectory: true)
        pasteboard = NSPasteboard.withUniqueName()
        suiteName = "ClipboardQueueTests-\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suiteName) else {
            preconditionFailure("UserDefaults rejected the suite name \(suiteName)")
        }
        self.defaults = defaults
    }

    /// Writes `lists` as the save file, as if a previous launch had saved them.
    func save(_ lists: [ClipList]) {
        persistence.saveLists(lists)
    }

    func makeStore() -> AppStore {
        AppStore(
            persistence: persistence, pasteboard: pasteboard,
            defaults: defaults, watchPasteboard: false)
    }

    /// The text currently on this harness's pasteboard.
    var clipboard: String? { pasteboard.string(forType: .string) }

    /// Simulates the user copying something in another application.
    func userCopies(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    func cleanUp() {
        pasteboard.releaseGlobally()
        defaults.removePersistentDomain(forName: suiteName)
        try? FileManager.default.removeItem(at: directory)
    }
}

func list(_ texts: [String], name: String = "Test", cursor: Int = 0) -> ClipList {
    ClipList(name: name, items: texts.map { QueueItem(text: $0) }, cursor: cursor)
}

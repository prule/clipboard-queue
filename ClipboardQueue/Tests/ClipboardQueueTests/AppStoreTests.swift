import Foundation
import Testing

@testable import ClipboardQueue

/// Behaviour from the `queue-advance`, `starter-content`,
/// `list-storage-location` and `queue-status-display` specs, checked against
/// an isolated `AppStore` (see `Harness`).
@MainActor
@Suite("AppStore")
struct AppStoreTests {

    // MARK: - Launch and persistence

    @Test("First launch seeds, saves, and puts item 01 on the clipboard")
    func firstLaunch() throws {
        let h = Harness()
        defer { h.cleanUp() }
        let store = h.makeStore()

        #expect(store.lists.map(\.name) == ["Git demo"])
        #expect(store.cursor == 0)
        #expect(h.clipboard == Seed.gitDemo[0])
        let saved = try #require(try h.persistence.loadLists())
        #expect(saved == store.lists)
    }

    @Test("An existing save file is loaded as-is and never re-seeded")
    func existingSaveFile() {
        let h = Harness()
        defer { h.cleanUp() }
        let mine = [list(["x", "y"], name: "Mine", cursor: 1)]
        h.save(mine)

        let store = h.makeStore()
        #expect(store.lists == mine)
        #expect(h.clipboard == "y")
    }

    @Test("Edits are written to the save file")
    func editsPersist() throws {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b"])])
        let store = h.makeStore()

        store.advance()
        store.newList()

        let saved = try #require(try h.persistence.loadLists())
        #expect(saved.count == 2)
        #expect(saved[0].cursor == 1)
    }

    @Test("Settings round-trip through the defaults suite")
    func settingsPersist() {
        let h = Harness()
        defer { h.cleanUp() }
        let first = h.makeStore()
        first.accent = .rust
        first.endBehaviour = .loop
        first.density = .compact

        let second = h.makeStore()
        #expect(second.accent == .rust)
        #expect(second.endBehaviour == .loop)
        #expect(second.density == .compact)
    }

    // MARK: - A lists file that can't be read

    private let damaged = Data("[{ not json".utf8)

    @Test("A damaged save file is kept, byte for byte, and the app starts fresh")
    func damagedFileIsKept() throws {
        let h = Harness()
        defer { h.cleanUp() }
        try h.write(damaged, to: "lists.json")

        let store = h.makeStore()
        #expect(h.contents(of: "lists.unreadable.json") == damaged)
        #expect(store.lists.map(\.name) == ["Git demo"])
        #expect(try h.persistence.loadLists() == store.lists)
    }

    @Test("Keeping a damaged file never overwrites one kept earlier")
    func earlierKeptFileSurvives() throws {
        let h = Harness()
        defer { h.cleanUp() }
        let earlier = Data("earlier".utf8)
        try h.write(earlier, to: "lists.unreadable.json")
        try h.write(damaged, to: "lists.json")

        _ = h.makeStore()
        #expect(h.contents(of: "lists.unreadable.json") == earlier)
        #expect(h.contents(of: "lists.unreadable-2.json") == damaged)
    }

    @Test("The alert names the reason and where the damaged file was kept")
    func alertForKeptFile() throws {
        let h = Harness()
        defer { h.cleanUp() }
        try h.write(damaged, to: "lists.json")

        let failure = try #require(h.makeStore().loadFailure)
        #expect(!failure.reason.isEmpty)
        #expect(failure.explanation.contains(failure.reason))
        #expect(failure.explanation.contains(h.directory.appendingPathComponent("lists.unreadable.json").path))
    }

    @Test("A damaged file that can't be renamed is never written to")
    func unmovableFileIsLeftAlone() throws {
        let h = Harness()
        defer { h.cleanUp() }
        try h.write(damaged, to: "lists.json")
        try h.setFolderWritable(false)
        let store = h.makeStore()
        // Writable again, so only the app's own restraint protects the file.
        try h.setFolderWritable(true)

        store.advance()
        #expect(h.contents(of: "lists.json") == damaged)
        #expect(store.cursor == 1)
        #expect(store.statusNote == "Not saved — changes will be lost when you quit")
        #expect(store.loadFailure?.explanation.contains("won't be saved") == true)
    }

    @Test("A kept file loads again once it is repaired and renamed back")
    func restoredFile() throws {
        let h = Harness()
        defer { h.cleanUp() }
        try h.write(damaged, to: "lists.json")
        _ = h.makeStore()
        let mine = [list(["x", "y"], name: "Mine", cursor: 1)]
        try h.write(JSONEncoder().encode(mine), to: "lists.unreadable.json")
        try FileManager.default.removeItem(at: h.persistence.url)
        try FileManager.default.moveItem(
            at: h.directory.appendingPathComponent("lists.unreadable.json"), to: h.persistence.url)

        let store = h.makeStore()
        #expect(store.lists == mine)
        #expect(store.loadFailure == nil)
    }

    @Test("A valid file with no lists is loaded, not replaced")
    func noLists() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([])

        let store = h.makeStore()
        #expect(store.lists.isEmpty)
        #expect(store.loadFailure == nil)
    }

    // MARK: - Saves that fail

    /// Puts a plain file where the save folder belongs, so every save fails.
    private func blockSaving(_ h: Harness) throws {
        try FileManager.default.removeItem(at: h.directory)
        try Data().write(to: h.directory)
    }

    @Test("A failed save is reported and the queue carries on")
    func failedSave() throws {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b"])])
        let store = h.makeStore()
        #expect(store.clipboardCaption == "Clipboard")
        try blockSaving(h)

        store.advance()
        #expect(store.running)
        #expect(h.clipboard == "b")
        #expect(store.statusNote == "Not saved — changes will be lost when you quit")
        #expect(store.clipboardCaption == "Clipboard · not saved")
    }

    @Test("The next save that works catches up and clears the report")
    func savingRecovers() throws {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b", "c"])])
        let store = h.makeStore()
        try blockSaving(h)
        store.newList()
        try FileManager.default.removeItem(at: h.directory)

        store.newList()
        #expect(try h.persistence.loadLists() == store.lists)
        #expect(store.lists.count == 3)
        #expect(store.statusNote == "Queue holds the clipboard")
        #expect(store.clipboardCaption == "Clipboard")
    }

    @Test("Not saved is shown while parked, at the end of a list and on an empty list")
    func notSavedInEveryState() throws {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b"])])
        let store = h.makeStore()
        store.endBehaviour = .stop
        try blockSaving(h)
        let notSaved = "Not saved — changes will be lost when you quit"

        store.advance()
        h.userCopies("mine")
        store.pollPasteboard()
        #expect(!store.running)
        #expect(store.statusNote == notSaved)
        #expect(store.primaryButtonLabel == "Resume")

        store.advance()
        #expect(store.parkReason == .endOfList)
        #expect(store.statusNote == notSaved)

        store.newList()
        #expect(store.itemCount == 0)
        #expect(store.statusNote == notSaved)
    }

    // MARK: - Advancing

    @Test("Advancing puts the next item on the clipboard")
    func advance() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b", "c"])])
        let store = h.makeStore()

        store.advance()
        #expect(store.cursor == 1)
        #expect(h.clipboard == "b")
        #expect(store.counter == "2 of 3")
    }

    @Test("Back from the first item stays on the first item")
    func backAtStart() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b"])])
        let store = h.makeStore()

        store.back()
        #expect(store.cursor == 0)
        #expect(h.clipboard == "a")
    }

    @Test("Jumping to a row puts that item on the clipboard; out of range is ignored")
    func jump() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b", "c"])])
        let store = h.makeStore()

        store.jump(to: 2)
        #expect(h.clipboard == "c")
        store.jump(to: 9)
        #expect(store.cursor == 2)
    }

    @Test("Reset returns to item 01")
    func reset() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b", "c"], cursor: 2)])
        let store = h.makeStore()

        store.reset()
        #expect(store.cursor == 0)
        #expect(h.clipboard == "a")
    }

    // MARK: - End of list

    @Test("Stop: advancing past the last item parks on the last item")
    func endStop() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b"], cursor: 1)])
        let store = h.makeStore()
        store.endBehaviour = .stop

        store.advance()
        #expect(store.cursor == 1)
        #expect(!store.running)
        #expect(store.statusNote == "Finished — end of list")
        #expect(store.nextText == "— end of list —")
    }

    @Test("Loop: advancing past the last item wraps to item 01")
    func endLoop() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b"], cursor: 1)])
        let store = h.makeStore()
        store.endBehaviour = .loop

        #expect(store.nextText == "a")
        store.advance()
        #expect(store.cursor == 0)
        #expect(store.running)
        #expect(h.clipboard == "a")
    }

    // MARK: - Parking

    @Test("An outside copy parks the queue, keeps its place, and leaves the clipboard alone")
    func outsideCopyParks() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b", "c"], cursor: 1)])
        let store = h.makeStore()

        h.userCopies("my own text")
        store.pollPasteboard()

        #expect(!store.running)
        #expect(store.cursor == 1)
        #expect(store.primaryButtonLabel == "Resume")
        #expect(store.statusNote == "Parked — you copied something else")
        store.writeCurrentToPasteboard()
        #expect(h.clipboard == "my own text")
    }

    @Test("The app's own writes do not park the queue")
    func ownWriteDoesNotPark() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b"])])
        let store = h.makeStore()

        store.advance()
        store.pollPasteboard()
        #expect(store.running)
    }

    @Test("Resuming from parked writes the current item without advancing")
    func resume() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b", "c"], cursor: 1)])
        let store = h.makeStore()
        h.userCopies("mine")
        store.pollPasteboard()

        store.togglePaste()
        #expect(store.running)
        #expect(store.cursor == 1)
        #expect(h.clipboard == "b")
        #expect(store.primaryButtonLabel == "Next item")
    }

    @Test("Parked at the end of a list, the primary action resumes on the last item")
    func resumeAtEnd() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b"], cursor: 1)])
        let store = h.makeStore()
        store.endBehaviour = .stop
        store.advance()
        #expect(!store.running)
        h.userCopies("mine")
        store.pollPasteboard()

        store.togglePaste()
        #expect(store.running)
        #expect(store.cursor == 1)
        #expect(h.clipboard == "b")

        store.togglePaste()
        #expect(!store.running)
        #expect(store.statusNote == "Finished — end of list")
    }

    @Test("Skipping from parked moves to the next item and resumes")
    func skipFromParked() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b", "c"], cursor: 1)])
        let store = h.makeStore()
        h.userCopies("mine")
        store.pollPasteboard()

        store.advance()
        #expect(store.running)
        #expect(store.cursor == 2)
        #expect(h.clipboard == "c")
    }

    @Test("Capture on copy appends the copied text and still parks")
    func captureOnCopy() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a"])])
        let store = h.makeStore()
        store.captureOnCopy = true

        h.userCopies("captured")
        store.pollPasteboard()

        #expect(store.activeList?.items.map(\.text) == ["a", "captured"])
        #expect(!store.running)
    }

    // MARK: - Empty lists and editing

    @Test("An empty list is inert: no crash, no clipboard write")
    func emptyList() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list([])])
        h.userCopies("untouched")
        let store = h.makeStore()

        store.advance()
        store.back()
        store.togglePaste()
        store.jump(to: 0)
        #expect(h.clipboard == "untouched")
        #expect(store.counter == "0 of 0")
        #expect(store.progress == 0)
        #expect(store.currentText == "— empty list —")
    }

    @Test("Editing items trims blank lines and clamps the cursor")
    func replaceItems() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a", "b", "c", "d"], cursor: 3)])
        let store = h.makeStore()

        store.replaceItems(with: "  one \n\n two\n   \n")
        #expect(store.activeList?.items.map(\.text) == ["one", "two"])
        #expect(store.cursor == 1)
        #expect(h.clipboard == "two")
        #expect(store.activeItemsAsText == "one\ntwo")
    }

    @Test("New lists get unique names and become active")
    func newListNames() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a"])])
        let store = h.makeStore()

        store.newList()
        store.newList()
        #expect(store.lists.map(\.name) == ["Test", "New list", "New list 2"])
        #expect(store.activeList?.name == "New list 2")
    }

    @Test("Renaming to an empty name keeps the old name")
    func renameEmpty() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a"], name: "Keep")])
        let store = h.makeStore()
        let id = store.lists[0].id

        store.rename(list: id, to: "")
        #expect(store.lists[0].name == "Keep")
        store.rename(list: id, to: "Renamed")
        #expect(store.lists[0].name == "Renamed")
    }

    @Test("Deleting the active list selects the first remaining list")
    func deleteActive() {
        let h = Harness()
        defer { h.cleanUp() }
        h.save([list(["a"], name: "One"), list(["b"], name: "Two")])
        let store = h.makeStore()
        store.select(list: store.lists[1])
        #expect(h.clipboard == "b")

        store.delete(list: store.lists[1].id)
        #expect(store.activeList?.name == "One")
        #expect(h.clipboard == "a")
    }
}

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

        #expect(store.lists.map(\.name) == ["Sample quotes"])
        #expect(store.cursor == 0)
        #expect(h.clipboard == Seed.quotes[0])
        let saved = try #require(h.persistence.loadLists())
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

        let saved = try #require(h.persistence.loadLists())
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

import Foundation
import Testing

@testable import ClipboardQueue

@Suite("Models")
struct ModelsTests {

    @Test("List meta pluralises the item count")
    func meta() {
        #expect(list([]).meta == "0 items")
        #expect(list(["a"]).meta == "1 item")
        #expect(list(["a", "b"]).meta == "2 items")
    }

    @Test("Lists survive a JSON round trip unchanged")
    func codableRoundTrip() throws {
        let original = [list(["a", "b", "c"], name: "One", cursor: 2), list([], name: "Two")]
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode([ClipList].self, from: data)
        #expect(decoded == original)
    }

    @Test("Every accent maps to its specified hex value")
    func accents() {
        #expect(Accent.allCases.map(\.hex) == ["0a68d0", "1b1b1f", "0f7a53", "a03c1e"])
    }
}

/// `starter-content`: one quotes list that cannot be mistaken for personal or
/// financial data.
@Suite("Seed content")
struct SeedTests {

    @Test("Seeds exactly one list, Sample quotes, with 8 items")
    func oneList() {
        let lists = Seed.lists()
        #expect(lists.count == 1)
        #expect(lists[0].name == "Sample quotes")
        #expect(lists[0].items.count == 8)
        #expect(lists[0].cursor == 0)
    }

    @Test("No seeded item contains an @ or a digit", arguments: Seed.quotes)
    func noPersonalLookingData(quote: String) {
        #expect(!quote.contains("@"))
        #expect(quote.rangeOfCharacter(from: .decimalDigits) == nil)
    }
}

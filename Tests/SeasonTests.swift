import XCTest
@testable import ArquivoVivo

final class SeasonTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Lisbon")!
        return calendar
    }

    private func local(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    func testNorthernHemisphereBoundaries() {
        XCTAssertEqual(Season.current(local(2027, 1, 8), calendar: calendar), .inverno)
        XCTAssertEqual(Season.current(local(2027, 3, 20), calendar: calendar), .inverno)
        XCTAssertEqual(Season.current(local(2027, 3, 21), calendar: calendar), .primavera)
        XCTAssertEqual(Season.current(local(2027, 6, 20), calendar: calendar), .primavera)
        XCTAssertEqual(Season.current(local(2027, 6, 21), calendar: calendar), .verao)
        XCTAssertEqual(Season.current(local(2027, 9, 22), calendar: calendar), .verao)
        XCTAssertEqual(Season.current(local(2027, 9, 23), calendar: calendar), .outono)
        XCTAssertEqual(Season.current(local(2027, 12, 20), calendar: calendar), .outono)
        XCTAssertEqual(Season.current(local(2027, 12, 21), calendar: calendar), .inverno)
    }

    func testFeaturedMemoryRotatesThroughTheWholePool() {
        let content = ArchiveContent(
            schema: 1,
            version: 1,
            recipientName: "Laura",
            collections: [],
            memories: (0..<5).map { index in
                Memory(
                    id: "m\(index)",
                    photo: PhotoRef(kind: "blob", src: nil, id: "p\(index)"),
                    caption: "Foto \(index)",
                    date: "2024-07-14",
                    collectionId: nil,
                    createdAt: Double(index)
                )
            },
            letters: [],
            messages: [],
            seasonOverride: nil
        )

        var seen = Set<String>()
        for day in 1...40 {
            let date = calendar.date(from: DateComponents(year: 2027, month: 1, day: day))!
            if let memory = content.featured(on: date, calendar: calendar) {
                seen.insert(memory.id)
            }
        }
        XCTAssertEqual(seen.count, 5)
    }

    func testCollectionFilter() {
        let content = ArchiveContent(
            schema: 1,
            version: 1,
            recipientName: "Laura",
            collections: [ArchiveCollection(id: "c1", name: "Nós dois")],
            memories: [
                Memory(id: "a", photo: PhotoRef(kind: "blob", src: nil, id: "p1"), caption: "A", date: "2024-01-01", collectionId: "c1", createdAt: 0),
                Memory(id: "b", photo: PhotoRef(kind: "blob", src: nil, id: "p2"), caption: "B", date: "2024-01-02", collectionId: nil, createdAt: 0),
            ],
            letters: [],
            messages: [],
            seasonOverride: nil
        )

        XCTAssertEqual(content.memories(in: nil).count, 2)
        XCTAssertEqual(content.memories(in: "c1").map(\.id), ["a"])
        XCTAssertEqual(content.collectionName("c1"), "Nós dois")
    }

    func testArchiveURLWithoutScheme() {
        XCTAssertEqual(
            RemoteArchive.baseURL(from: "arquivo-vivo.pages.dev")?.absoluteString,
            "https://arquivo-vivo.pages.dev"
        )
        XCTAssertEqual(
            RemoteArchive.baseURL(from: " https://arquivo-vivo.pages.dev/ ")?.absoluteString,
            "https://arquivo-vivo.pages.dev/"
        )
        XCTAssertNil(RemoteArchive.baseURL(from: "   "))
    }

    func testBirthdayInLisbon() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = DateText.lisbon
        let birthday = calendar.date(from: DateComponents(year: 2027, month: 1, day: 8, hour: 0, minute: 30))!
        let eve = calendar.date(from: DateComponents(year: 2027, month: 1, day: 7, hour: 23, minute: 30))!
        XCTAssertTrue(DateText.isBirthday(birthday))
        XCTAssertFalse(DateText.isBirthday(eve))
    }
}

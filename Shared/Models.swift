import Foundation

enum Season: String, Codable, CaseIterable, Identifiable {
    case primavera
    case verao
    case outono
    case inverno

    var id: String { rawValue }

    var name: String {
        switch self {
        case .primavera: return "Primavera"
        case .verao: return "Verão"
        case .outono: return "Outono"
        case .inverno: return "Inverno"
        }
    }

    /// Northern hemisphere, matching the boundaries used by the PWA in Europe/Lisbon.
    static func current(_ date: Date = Date(), calendar: Calendar = .current) -> Season {
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        switch (month, day) {
        case (3, 21...), (4, _), (5, _), (6, 1...20):
            return .primavera
        case (6, 21...), (7, _), (8, _), (9, 1...22):
            return .verao
        case (9, 23...), (10, _), (11, _), (12, 1...20):
            return .outono
        default:
            return .inverno
        }
    }
}

struct ArchiveCollection: Codable, Identifiable, Equatable, Hashable {
    var id: String
    var name: String
}

struct PhotoRef: Codable, Equatable {
    var kind: String
    var src: String?
    var id: String?
}

struct Memory: Codable, Identifiable, Equatable {
    var id: String
    var photo: PhotoRef
    var caption: String
    var date: String
    var collectionId: String?
    var createdAt: Double
}

struct Letter: Codable, Identifiable, Equatable {
    var id: String
    var title: String
    var body: String
    var opensAt: String
    var kind: String
    var when: String?
    var createdAt: Double
}

struct DailyMessage: Codable, Identifiable, Equatable {
    var id: String
    var mood: String
    var text: String
    var date: String?
    var createdAt: Double
}

struct ArchiveContent: Codable, Equatable {
    var schema: Int
    var version: Int
    var recipientName: String
    var collections: [ArchiveCollection]
    var memories: [Memory]
    var letters: [Letter]
    var messages: [DailyMessage]
    var seasonOverride: Season?

    static let empty = ArchiveContent(
        schema: 1,
        version: 0,
        recipientName: "",
        collections: [],
        memories: [],
        letters: [],
        messages: [],
        seasonOverride: nil
    )

    var season: Season { seasonOverride ?? Season.current() }

    var recipient: String {
        recipientName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func memory(id: String?) -> Memory? {
        guard let id else { return nil }
        return memories.first { $0.id == id }
    }

    func collectionName(_ id: String?) -> String? {
        guard let id else { return nil }
        return collections.first { $0.id == id }?.name
    }

    func memories(in collectionID: String?) -> [Memory] {
        guard let collectionID, !collectionID.isEmpty else { return memories }
        return memories.filter { $0.collectionId == collectionID }
    }

    /// The same idea as the PWA's featured photo: stable for the whole day, rotating.
    func featured(on date: Date = Date(), in collectionID: String? = nil, calendar: Calendar = .current) -> Memory? {
        let pool = memories(in: collectionID)
        guard !pool.isEmpty else { return nil }
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        return pool[day % pool.count]
    }
}

enum DateText {
    static let lisbon = TimeZone(identifier: "Europe/Lisbon") ?? .current

    static func short(_ isoDay: String) -> String {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "pt_PT")
        parser.timeZone = lisbon
        parser.dateFormat = "yyyy-MM-dd"
        guard let date = parser.date(from: isoDay) else { return isoDay }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_PT")
        formatter.timeZone = lisbon
        formatter.dateFormat = "dd.MM.yy"
        return formatter.string(from: date)
    }

    static func header(_ date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_PT")
        formatter.timeZone = lisbon
        formatter.dateFormat = "EEE · d MMM"
        return formatter.string(from: date)
            .replacingOccurrences(of: ".", with: "")
            .uppercased()
    }

    static func greeting(_ date: Date = Date()) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = lisbon
        switch calendar.component(.hour, from: date) {
        case 0..<6: return "Boa madrugada"
        case 6..<12: return "Bom dia"
        case 12..<19: return "Boa tarde"
        default: return "Boa noite"
        }
    }

    static func isBirthday(_ date: Date = Date()) -> Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = lisbon
        return calendar.component(.month, from: date) == 1
            && calendar.component(.day, from: date) == 8
    }
}

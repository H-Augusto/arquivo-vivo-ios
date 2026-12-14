import AppIntents
import Foundation

struct CollectionEntity: AppEntity {
    let id: String
    let name: String

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Coleção" }
    static var defaultQuery = CollectionQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: LocalizedStringResource(stringLiteral: name))
    }
}

extension CollectionEntity {
    init(_ collection: ArchiveCollection) {
        self.init(id: collection.id, name: collection.name)
    }
}

struct CollectionQuery: EntityQuery {
    func entities(for identifiers: [CollectionEntity.ID]) async throws -> [CollectionEntity] {
        let content = SharedStore.loadContent() ?? .empty
        return content.collections
            .filter { identifiers.contains($0.id) }
            .map(CollectionEntity.init)
    }

    func suggestedEntities() async throws -> [CollectionEntity] {
        let content = SharedStore.loadContent() ?? .empty
        return content.collections.map(CollectionEntity.init)
    }

    func defaultResult() async -> CollectionEntity? {
        nil
    }
}

struct MemoryWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Memória"
    static var description = IntentDescription("Escolha qual coleção aparece no widget.")

    @Parameter(title: "Coleção")
    var collection: CollectionEntity?
}

import Foundation
import SwiftUI
import WidgetKit

struct MemoryProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> MemoryEntry {
        .placeholder(season: Season.current())
    }

    func snapshot(for configuration: MemoryWidgetIntent, in context: Context) async -> MemoryEntry {
        entry(for: configuration, date: Date())
    }

    func timeline(for configuration: MemoryWidgetIntent, in context: Context) async -> Timeline<MemoryEntry> {
        let now = Date()
        let current = entry(for: configuration, date: now)
        let calendar = Calendar.current
        let nextChange = calendar.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 5),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(6 * 3600)
        return Timeline(entries: [current], policy: .after(nextChange))
    }

    private func entry(for configuration: MemoryWidgetIntent, date: Date) -> MemoryEntry {
        let content = SharedStore.loadContent() ?? .empty
        let season = content.season
        let memory = content.featured(on: date, in: configuration.collection?.id)
        let widgetMemory = memory.map { item in
            WidgetMemory(
                id: item.id,
                caption: item.caption,
                dateLabel: DateText.short(item.date),
                collectionName: content.collectionName(item.collectionId),
                image: item.photo.kind == "blob" ? ImageLoader.photo(id: item.photo.id ?? "", maxPixel: 900) : nil
            )
        }

        return MemoryEntry(
            date: date,
            memory: widgetMemory,
            palette: season.palette,
            season: season,
            recipient: content.recipient
        )
    }
}

struct ArquivoVivoWidget: Widget {
    private let kind = "ArquivoVivoWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: MemoryWidgetIntent.self, provider: MemoryProvider()) { entry in
            MemoryWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Memória do dia")
        .description("Uma foto do arquivo, trocada a cada dia. Escolha a coleção.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct ArquivoVivoWidgets: WidgetBundle {
    var body: some Widget {
        ArquivoVivoWidget()
    }
}

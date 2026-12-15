import SwiftUI
import UIKit
import WidgetKit

struct WidgetMemory: Identifiable {
    let id: String
    let caption: String
    let dateLabel: String
    let collectionName: String?
    let image: UIImage?
}

struct MemoryEntry: TimelineEntry {
    let date: Date
    let memory: WidgetMemory?
    let palette: SeasonPalette
    let season: Season
    let recipient: String

    static func placeholder(season: Season = .inverno) -> MemoryEntry {
        MemoryEntry(
            date: Date(),
            memory: WidgetMemory(
                id: "placeholder",
                caption: "Uma foto guardada para você.",
                dateLabel: "08.01.27",
                collectionName: "Nós dois",
                image: nil
            ),
            palette: season.palette,
            season: season,
            recipient: "Laura"
        )
    }
}

/// The widget's visual content. Kept free of WidgetKit environment so snapshot tests
/// can render every family directly with ImageRenderer.
struct MemoryWidgetContent: View {
    let entry: MemoryEntry
    let family: WidgetFamily

    var body: some View {
        if let memory = entry.memory {
            switch family {
            case .systemSmall:
                small(memory)
            case .systemLarge:
                large(memory)
            default:
                medium(memory)
            }
        } else {
            empty
        }
    }

    private var palette: SeasonPalette { entry.palette }

    private var compact: Bool { family == .systemSmall }

    private var labelFont: Font {
        .system(size: compact ? 8 : 9, weight: .semibold, design: .monospaced)
    }

    private var captionFont: Font {
        switch family {
        case .systemSmall: return .system(size: 12, design: .serif)
        case .systemLarge: return .system(size: 23, design: .serif)
        default: return .system(size: 17, design: .serif)
        }
    }

    private var footer: String {
        let name = entry.recipient.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "ARQUIVO VIVO" : name.uppercased()
    }

    // MARK: - Families

    private func small(_ memory: WidgetMemory) -> some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            photo(memory)
                .frame(width: width, height: proxy.size.height)
                .clipped()
                .overlay(alignment: .bottom) {
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 96)
                    .allowsHitTesting(false)
                }
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("MEMÓRIA · \(memory.dateLabel)")
                            .font(labelFont)
                            .tracking(1.1)
                            .foregroundStyle(.white.opacity(0.88))
                            .lineLimit(1)
                        Text(memory.caption.isEmpty ? "Sem legenda" : memory.caption)
                            .font(.system(size: 12, design: .serif))
                            .italic()
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                    }
                    .frame(width: max(0, width - 20), alignment: .leading)
                    .padding(10)
                }
        }
        .clipped()
    }

    private func medium(_ memory: WidgetMemory) -> some View {
        HStack(spacing: 0) {
            photo(memory)
                .frame(width: 136)
                .clipped()
            VStack(alignment: .leading, spacing: 5) {
                Text("MEMÓRIA · \(memory.dateLabel)")
                    .font(labelFont)
                    .tracking(1.2)
                    .foregroundStyle(palette.muted)
                Text(memory.caption.isEmpty ? "Sem legenda" : memory.caption)
                    .font(captionFont)
                    .italic()
                    .foregroundStyle(palette.ink)
                    .lineLimit(3)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    SombraMark(size: 20, season: entry.season)
                    Text(footer)
                        .font(.system(size: 8, weight: .semibold, design: .monospaced))
                        .tracking(1)
                        .foregroundStyle(palette.muted)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(palette.muted)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(palette.surface)
        }
    }

    private func large(_ memory: WidgetMemory) -> some View {
        VStack(spacing: 0) {
            photo(memory)
                .frame(height: 232)
                .clipped()
                .overlay(alignment: .topLeading) {
                    Text("MEMÓRIA DO DIA")
                        .font(.system(size: 8, weight: .semibold, design: .monospaced))
                        .tracking(1.3)
                        .foregroundStyle(palette.ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(palette.surface.opacity(0.92), in: Capsule())
                        .padding(10)
                }
            VStack(alignment: .leading, spacing: 7) {
                Text(memory.dateLabel + (memory.collectionName.map { " · \($0.uppercased())" } ?? ""))
                    .font(labelFont)
                    .tracking(1.2)
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
                Text(memory.caption.isEmpty ? "Sem legenda" : memory.caption)
                    .font(captionFont)
                    .italic()
                    .foregroundStyle(palette.ink)
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                HStack(spacing: 7) {
                    SombraMark(size: 22, season: entry.season)
                    Text(footer)
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(palette.muted)
                    Spacer(minLength: 0)
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(palette.muted)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(palette.surface)
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SombraMark(size: compact ? 26 : 30, season: entry.season)
                Spacer(minLength: 0)
                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(palette.muted)
            }
            Spacer(minLength: 0)
            Text("Ainda sem memórias")
                .font(compact ? .system(size: 14, design: .serif) : .system(size: 18, design: .serif))
                .italic()
                .foregroundStyle(palette.ink)
            Text(compact ? "Abra o Arquivo Vivo." : "Abra o Arquivo Vivo para receber as fotos e as cartas.")
                .font(.system(size: compact ? 9 : 11))
                .foregroundStyle(palette.muted)
                .lineLimit(3)
            Text("ARQUIVO VIVO")
                .font(.system(size: 8, weight: .semibold, design: .monospaced))
                .tracking(1.4)
                .foregroundStyle(palette.muted)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private func photo(_ memory: WidgetMemory) -> some View {
        if let image = memory.image {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(
                    colors: [palette.accent.opacity(0.34), palette.surface],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "pawprint.fill")
                    .font(.system(size: compact ? 30 : 44))
                    .foregroundStyle(palette.ink.opacity(0.18))
            }
        }
    }
}

struct MemoryWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MemoryEntry

    var body: some View {
        MemoryWidgetContent(entry: entry, family: family)
            .containerBackground(for: .widget) {
                LinearGradient(
                    colors: [entry.palette.background, entry.palette.backgroundTwo],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
            .widgetURL(entry.memory.flatMap { URL(string: "arquivovivo://memoria/\($0.id)") })
    }
}

import SwiftUI

struct MemoriesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var filter: String?

    private var content: ArchiveContent { store.content }
    private var palette: SeasonPalette { content.season.palette }
    private var memories: [Memory] { content.memories(in: filter) }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if !content.collections.isEmpty {
                        filters
                    }
                    if memories.isEmpty {
                        emptyState
                    } else {
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 18) {
                            ForEach(memories) { memory in
                                NavigationLink {
                                    MemoryDetailView(memory: memory)
                                } label: {
                                    card(memory)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .background(ScreenBackground(palette: palette))
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            LabelText(text: "MEMÓRIAS", color: palette.muted)
            Text(memories.count == 1 ? "Uma foto guardada." : "\(memories.count) fotos guardadas.")
                .font(.system(size: 29, weight: .medium, design: .serif))
                .italic()
                .foregroundStyle(palette.ink)
        }
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                chip(title: "Todas", selected: filter == nil) {
                    filter = nil
                }
                ForEach(content.collections) { collection in
                    chip(title: collection.name, selected: filter == collection.id) {
                        filter = collection.id
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
    }

    private func chip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(1.1)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .foregroundStyle(selected ? palette.onAccent : palette.ink)
                .background(selected ? palette.ink : palette.surface)
                .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func card(_ memory: Memory) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            MemoryPhoto(memory: memory, palette: palette, maxPixel: 700)
                .frame(height: 146)
                .frame(maxWidth: .infinity)
            Text(memory.caption.isEmpty ? "Sem legenda" : memory.caption)
                .font(.system(size: 13, weight: .medium, design: .serif))
                .foregroundStyle(palette.ink)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            LabelText(text: DateText.short(memory.date), color: palette.muted, size: 8)
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Nada por aqui ainda.")
                .font(.system(size: 21, weight: .medium, design: .serif))
                .italic()
                .foregroundStyle(palette.ink)
            Text("Abra o Arquivo Vivo publicado no endereço configurado ou importe um .avivo em Ajustes.")
                .font(.system(size: 14))
                .foregroundStyle(palette.muted)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.surface)
        .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
    }
}

struct MemoryDetailView: View {
    let memory: Memory
    @EnvironmentObject private var store: AppStore

    private var content: ArchiveContent { store.content }
    private var palette: SeasonPalette { content.season.palette }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                photo
                LabelText(
                    text: [content.collectionName(memory.collectionId)?.uppercased(), DateText.short(memory.date)]
                        .compactMap { $0 }
                        .joined(separator: " · "),
                    color: palette.muted
                )
                Text(memory.caption.isEmpty ? "Sem legenda" : memory.caption)
                    .font(.system(size: 27, weight: .medium, design: .serif))
                    .italic()
                    .foregroundStyle(palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    SombraMark(size: 24, season: content.season)
                    Text("Guardada no Arquivo Vivo.")
                        .font(.system(size: 12, design: .serif))
                        .italic()
                        .foregroundStyle(palette.muted)
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
        .scrollIndicators(.hidden)
        .background(ScreenBackground(palette: palette))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                LabelText(text: "MEMÓRIA", color: palette.muted)
            }
        }
        .toolbar(.visible, for: .navigationBar)
    }

    @ViewBuilder
    private var photo: some View {
        if memory.photo.kind == "blob",
           let id = memory.photo.id,
           let image = ImageLoader.photo(id: id, maxPixel: 2000) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
        } else {
            ZStack {
                palette.surface
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(palette.ink.opacity(0.2))
            }
            .frame(height: 240)
            .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
        }
    }
}

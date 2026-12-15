import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: AppStore

    private var palette: SeasonPalette { store.palette }

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Hoje", systemImage: "sparkles") }
            MemoriesView()
                .tabItem { Label("Memórias", systemImage: "photo.on.rectangle") }
            SettingsView()
                .tabItem { Label("Ajustes", systemImage: "slider.horizontal.3") }
        }
        .tint(palette.accent)
        .preferredColorScheme(.light)
        .sheet(item: selectedMemory) { memory in
            NavigationStack {
                MemoryDetailView(memory: memory)
            }
            .tint(palette.accent)
        }
        .task {
            await store.syncOnLaunchIfNeeded()
        }
    }

    private var selectedMemory: Binding<Memory?> {
        Binding(
            get: { store.content.memory(id: store.selectedMemoryID) },
            set: { value in
                if value == nil { store.selectedMemoryID = nil }
            }
        )
    }
}

struct HomeView: View {
    @EnvironmentObject private var store: AppStore

    private var content: ArchiveContent { store.content }
    private var palette: SeasonPalette { content.season.palette }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    if let featured = content.featured() {
                        NavigationLink {
                            MemoryDetailView(memory: featured)
                        } label: {
                            featuredCard(featured)
                        }
                        .buttonStyle(.plain)
                    } else {
                        emptyCard
                    }
                    if content.memories.count > 1 {
                        recentSection
                    }
                    footer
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
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                LabelText(text: DateText.header(), color: palette.muted)
                Text(greeting)
                    .font(.system(size: 32, weight: .medium, design: .serif))
                    .italic()
                    .foregroundStyle(palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            SombraMark(size: 46, season: content.season)
        }
    }

    private var greeting: String {
        let name = content.recipient.trimmingCharacters(in: .whitespacesAndNewlines)
        if DateText.isBirthday() {
            return name.isEmpty ? "Feliz aniversário." : "Feliz aniversário, \(name)."
        }
        let salute = DateText.greeting()
        return name.isEmpty ? "\(salute)." : "\(salute), \(name)."
    }

    private func featuredCard(_ memory: Memory) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MemoryPhoto(memory: memory, palette: palette, maxPixel: 1400)
                .frame(height: 228)
                .frame(maxWidth: .infinity)
            VStack(alignment: .leading, spacing: 5) {
                LabelText(
                    text: [content.collectionName(memory.collectionId)?.uppercased(), DateText.short(memory.date)]
                        .compactMap { $0 }
                        .joined(separator: " · "),
                    color: palette.muted
                )
                Text(memory.caption.isEmpty ? "Sem legenda" : memory.caption)
                    .font(.system(size: 21, weight: .medium, design: .serif))
                    .italic()
                    .foregroundStyle(palette.ink)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.surface)
        }
        .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Memórias")
                    .font(.system(size: 24, weight: .medium, design: .serif))
                    .italic()
                    .foregroundStyle(palette.ink)
                Spacer()
                Text("\(content.memories.count)")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(palette.muted)
            }

            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(Array(content.memories.prefix(8))) { memory in
                        NavigationLink {
                            MemoryDetailView(memory: memory)
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                MemoryPhoto(memory: memory, palette: palette, maxPixel: 500)
                                    .frame(width: 124, height: 124)
                                Text(memory.caption.isEmpty ? "Sem legenda" : memory.caption)
                                    .font(.system(size: 12, weight: .medium, design: .serif))
                                    .foregroundStyle(palette.ink)
                                    .lineLimit(1)
                                    .frame(width: 124, alignment: .leading)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            LabelText(text: "O ARQUIVO ESTÁ VAZIO", color: palette.muted)
            Text("Assim que o conteúdo chegar, a memória do dia aparece aqui.")
                .font(.system(size: 20, weight: .medium, design: .serif))
                .italic()
                .foregroundStyle(palette.ink)
            Text("Em Ajustes, informe o endereço publicado ou importe um arquivo .avivo.")
                .font(.system(size: 14))
                .foregroundStyle(palette.muted)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.surface)
        .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
    }

    private var footer: some View {
        HStack(spacing: 8) {
            SombraMark(size: 22, season: content.season)
            Text("Feito devagar, para durar.")
                .font(.system(size: 12, design: .serif))
                .italic()
                .foregroundStyle(palette.muted)
        }
        .padding(.top, 6)
    }
}

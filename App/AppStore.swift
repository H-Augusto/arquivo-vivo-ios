import Foundation
import SwiftUI
import WidgetKit

@MainActor
final class AppStore: ObservableObject {
    @Published var content: ArchiveContent
    @Published var syncing = false
    @Published var message: String?
    @Published var selectedMemoryID: String?

    init() {
        content = SharedStore.loadContent() ?? .empty
    }

    var palette: SeasonPalette { content.season.palette }

    var isConfigured: Bool {
        !SharedStore.archiveURLString.isEmpty && !SharedStore.archivePassword.isEmpty
    }

    func open(_ url: URL) {
        guard url.scheme == "arquivovivo" else { return }
        let parts = url.pathComponents.filter { $0 != "/" }
        guard url.host == "memoria", let id = parts.first else { return }
        if content.memory(id: id) != nil {
            selectedMemoryID = id
        }
    }

    func syncOnLaunchIfNeeded() async {
        guard isConfigured else { return }
        await sync(announcing: false)
    }

    func sync(announcing: Bool = true) async {
        guard !syncing else { return }
        syncing = true
        defer { syncing = false }

        do {
            let payload = try await RemoteArchive.download()
            try SharedStore.save(payload: payload)
            content = payload.content
            WidgetCenter.shared.reloadAllTimelines()
            if announcing {
                message = "Atualizado para a versão \(payload.content.version)."
            }
        } catch {
            if announcing {
                message = error.localizedDescription
            }
        }
    }

    func importArchive(_ url: URL, password: String) async {
        guard !password.isEmpty else {
            message = "Digite a senha do arquivo antes de escolher o .avivo."
            return
        }
        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }

        do {
            let data = try Data(contentsOf: url)
            let payload = try ArchiveCrypto.decrypt(data, password: password)
            try SharedStore.save(payload: payload)
            content = payload.content
            WidgetCenter.shared.reloadAllTimelines()
            message = "Conteúdo importado: \(payload.content.memories.count) memórias."
        } catch {
            message = error.localizedDescription
        }
    }

    func dismissMessage() {
        message = nil
    }
}

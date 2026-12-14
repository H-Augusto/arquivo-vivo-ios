import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore

    @State private var url = SharedStore.archiveURLString
    @State private var password = SharedStore.archivePassword
    @State private var importPassword = ""
    @State private var showImporter = false

    private let archiveType = UTType(filenameExtension: "avivo") ?? .data

    private var palette: SeasonPalette { store.palette }

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                if let message = store.message {
                    banner(message)
                }
                remoteSection
                backupSection
                widgetSection
                aboutSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
        .background(ScreenBackground(palette: palette))
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [archiveType]) { result in
            switch result {
            case .success(let picked):
                Task {
                    await store.importArchive(picked, password: importPassword)
                    if store.message?.hasPrefix("Conteúdo importado") == true {
                        importPassword = ""
                    }
                }
            case .failure(let error):
                store.message = error.localizedDescription
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            LabelText(text: "AJUSTES", color: palette.muted)
            Text("O arquivo e o widget.")
                .font(.system(size: 29, weight: .medium, design: .serif))
                .italic()
                .foregroundStyle(palette.ink)
        }
    }

    private func banner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(message)
                .font(.system(size: 13))
                .foregroundStyle(palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                store.dismissMessage()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(palette.muted)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(palette.surface)
        .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
    }

    private var remoteSection: some View {
        section("ARQUIVO PUBLICADO") {
            Text("O mesmo endereço que você usa no app do navegador. O app baixa o latest.json e o .avivo criptografado.")
                .font(.system(size: 13))
                .foregroundStyle(palette.muted)
                .fixedSize(horizontal: false, vertical: true)

            fieldLabel("ENDEREÇO")
            TextField("https://seu-site.pages.dev", text: $url)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
                .font(.system(size: 14, design: .monospaced))
                .foregroundStyle(palette.ink)
                .padding(12)
                .background(palette.backgroundTwo)
                .overlay(Rectangle().stroke(palette.line.opacity(0.6), lineWidth: 1))

            fieldLabel("SENHA DO ARQUIVO")
            SecureField("8+ caracteres", text: $password)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.system(size: 14, design: .monospaced))
                .foregroundStyle(palette.ink)
                .padding(12)
                .background(palette.backgroundTwo)
                .overlay(Rectangle().stroke(palette.line.opacity(0.6), lineWidth: 1))

            PrimaryButton(title: "Salvar endereço", palette: palette, filled: false) {
                SharedStore.saveConfig(url: url, password: password)
                store.message = "Endereço guardado neste aparelho."
            }

            PrimaryButton(
                title: store.syncing ? "Buscando…" : "Buscar novidades",
                palette: palette,
                disabled: store.syncing || url.isEmpty || password.isEmpty
            ) {
                SharedStore.saveConfig(url: url, password: password)
                Task { await store.sync() }
            }

            HStack(spacing: 8) {
                if store.syncing {
                    ProgressView()
                        .tint(palette.muted)
                }
                Text(statusText)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(palette.muted)
            }
        }
    }

    private var backupSection: some View {
        section("BACKUP .AVIVO") {
            Text("Escolha um arquivo exportado pelo modo autor. Ele já traz as fotos e as cartas.")
                .font(.system(size: 13))
                .foregroundStyle(palette.muted)

            fieldLabel("SENHA DO ARQUIVO")
            SecureField("senha usada na exportação", text: $importPassword)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(.system(size: 14, design: .monospaced))
                .foregroundStyle(palette.ink)
                .padding(12)
                .background(palette.backgroundTwo)
                .overlay(Rectangle().stroke(palette.line.opacity(0.6), lineWidth: 1))

            PrimaryButton(title: "Escolher .avivo", palette: palette, filled: false) {
                showImporter = true
            }
        }
    }

    private var widgetSection: some View {
        section("WIDGET") {
            Text("Toque e segure a Tela de Início → + → Arquivo Vivo. Escolha Pequeno, Médio ou Grande e, depois, a coleção.")
                .font(.system(size: 13))
                .foregroundStyle(palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Text("O widget troca de foto todo dia e abre a memória quando você toca.")
                .font(.system(size: 13))
                .foregroundStyle(palette.muted)
        }
    }

    private var aboutSection: some View {
        section("SOBRE") {
            HStack(spacing: 10) {
                SombraMark(size: 30, season: store.content.season)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Arquivo Vivo \(version)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palette.ink)
                    Text("Sem contas, sem rastreamento.")
                        .font(.system(size: 11))
                        .foregroundStyle(palette.muted)
                }
                Spacer(minLength: 0)
            }
            if let synced = SharedStore.lastSync {
                Text("Última atualização: \(Self.fullDate.string(from: synced))")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(palette.muted)
            }
        }
    }

    private var statusText: String {
        if let synced = SharedStore.lastSync {
            return "versão \(store.content.version) · \(Self.shortDate.string(from: synced))"
        }
        return store.isConfigured ? "ainda não sincronizado" : "sem endereço configurado"
    }

    private func fieldLabel(_ text: String) -> some View {
        LabelText(text: text, color: palette.muted, size: 9)
            .padding(.top, 2)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            LabelText(text: title, color: palette.muted)
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.surface)
        .overlay(Rectangle().stroke(palette.line, lineWidth: 1))
    }

    private static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_PT")
        formatter.dateFormat = "dd/MM HH:mm"
        return formatter
    }()

    private static let fullDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_PT")
        formatter.dateFormat = "dd/MM/yyyy 'às' HH:mm"
        return formatter
    }()
}

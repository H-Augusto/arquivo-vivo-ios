import Foundation

struct LatestFile: Decodable {
    var version: Int
    var archive: String
    var publishedAt: String?
}

enum RemoteError: LocalizedError {
    case missingConfig
    case invalidURL
    case http(Int)
    case invalidLatest

    var errorDescription: String? {
        switch self {
        case .missingConfig: return "Preencha o endereço e a senha do arquivo em Ajustes."
        case .invalidURL: return "Esse endereço não parece válido."
        case .http(let code): return "O servidor respondeu \(code). Tente de novo mais tarde."
        case .invalidLatest: return "O latest.json do servidor está em outro formato."
        }
    }
}

enum RemoteArchive {
    /// Accepts what people actually type: with or without https://.
    static func baseURL(from raw: String) -> URL? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        let withScheme = text.contains("://") ? text : "https://" + text
        return URL(string: withScheme)
    }

    /// Downloads latest.json + the encrypted archive from the static host and opens it.
    static func download() async throws -> ArchivePayload {
        let baseString = SharedStore.archiveURLString
        let password = SharedStore.archivePassword
        guard !baseString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !password.isEmpty else {
            throw RemoteError.missingConfig
        }
        guard let base = baseURL(from: baseString) else { throw RemoteError.invalidURL }

        let folderString = base.absoluteString.hasSuffix("/") ? base.absoluteString : base.absoluteString + "/"
        guard let folder = URL(string: folderString) else { throw RemoteError.invalidURL }

        let latestURL = folder.appendingPathComponent("latest.json")
        let latestData = try await fetch(latestURL)
        guard let latest = try? JSONDecoder().decode(LatestFile.self, from: latestData) else {
            throw RemoteError.invalidLatest
        }

        let archiveURL = URL(string: latest.archive, relativeTo: folder)?.absoluteURL
            ?? folder.appendingPathComponent(latest.archive)
        let archiveData = try await fetch(archiveURL)
        return try ArchiveCrypto.decrypt(archiveData, password: password)
    }

    private static func fetch(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 30
        request.setValue("no-store", forHTTPHeaderField: "Cache-Control")

        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw RemoteError.http(http.statusCode)
        }
        return data
    }
}

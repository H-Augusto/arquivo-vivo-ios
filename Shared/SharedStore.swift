import Foundation
import ImageIO
import UIKit

enum SharedStore {
    static let appGroupID = "group.com.hugusto.arquivovivo"
    private static let contentFileName = "content.json"
    private static let photosFolderName = "photos"
    private static let syncKey = "lastSync"
    private static let versionKey = "lastVersion"
    private static let urlKey = "archiveURL"
    private static let passwordKey = "archivePassword"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    static var containerURL: URL? {
        if let shared = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) {
            return shared
        }
        // Simulator/debug fallback when the App Group is not signed. The widget cannot
        // see this folder, so on device the group container is the real path.
        guard let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let fallback = support.appendingPathComponent("ArquivoVivo", isDirectory: true)
        try? FileManager.default.createDirectory(at: fallback, withIntermediateDirectories: true)
        return fallback
    }

    static var contentURL: URL? {
        containerURL?.appendingPathComponent(contentFileName)
    }

    static var photosURL: URL? {
        containerURL?.appendingPathComponent(photosFolderName, isDirectory: true)
    }

    static func loadContent() -> ArchiveContent? {
        guard let url = contentURL, let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(ArchiveContent.self, from: data)
    }

    static func save(payload: ArchivePayload) throws {
        guard let contentURL, let photosURL else { throw ArchiveError.storage }
        try FileManager.default.createDirectory(at: photosURL, withIntermediateDirectories: true)

        let referenced = Set(payload.content.memories.compactMap { memory -> String? in
            memory.photo.kind == "blob" ? memory.photo.id : nil
        })
        if let existing = try? FileManager.default.contentsOfDirectory(at: photosURL, includingPropertiesForKeys: nil) {
            for file in existing where !referenced.contains(file.deletingPathExtension().lastPathComponent) {
                try? FileManager.default.removeItem(at: file)
            }
        }

        for (id, photo) in payload.photos {
            guard let data = Data(base64Encoded: photo.b64) else { continue }
            try data.write(to: photosURL.appendingPathComponent(fileName(for: id)), options: .atomic)
        }

        let encoded = try JSONEncoder().encode(payload.content)
        try encoded.write(to: contentURL, options: .atomic)
        defaults.set(Date(), forKey: syncKey)
        defaults.set(payload.content.version, forKey: versionKey)
    }

    static func photoURL(for id: String) -> URL? {
        photosURL?.appendingPathComponent(fileName(for: id))
    }

    static func fileName(for id: String) -> String {
        let safe = id.replacingOccurrences(
            of: "[^A-Za-z0-9_-]",
            with: "_",
            options: .regularExpression
        )
        return (safe.isEmpty ? "foto" : safe) + ".jpg"
    }

    static var archiveURLString: String {
        get { defaults.string(forKey: urlKey) ?? "" }
        set { defaults.set(newValue, forKey: urlKey) }
    }

    static var archivePassword: String {
        get { defaults.string(forKey: passwordKey) ?? "" }
        set { defaults.set(newValue, forKey: passwordKey) }
    }

    static func saveConfig(url: String, password: String) {
        archiveURLString = url.trimmingCharacters(in: .whitespacesAndNewlines)
        archivePassword = password
    }

    static var lastSync: Date? {
        defaults.object(forKey: syncKey) as? Date
    }

    static var lastVersion: Int {
        defaults.integer(forKey: versionKey)
    }
}

enum ImageLoader {
    private static let cache = NSCache<NSString, UIImage>()

    /// Downsampled photo from the App Group, so widgets stay inside their memory budget.
    static func photo(id: String, maxPixel: CGFloat = 1200) -> UIImage? {
        let key = "\(id)-\(Int(maxPixel))" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        guard let url = SharedStore.photoURL(for: id) else { return nil }
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(url as CFURL, sourceOptions) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        let result = UIImage(cgImage: image)
        cache.setObject(result, forKey: key)
        return result
    }
}

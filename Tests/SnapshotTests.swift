import SwiftUI
import UIKit
import UniformTypeIdentifiers
import WidgetKit
import XCTest
@testable import ArquivoVivo

@MainActor
final class SnapshotTests: XCTestCase {
    private var testsDirectory: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    }

    func testWidgetFamilies() throws {
        let photoURL = testsDirectory.appendingPathComponent("Fixtures/foto-teste.jpg")
        let image = try XCTUnwrap(UIImage(contentsOfFile: photoURL.path))

        let entry = MemoryEntry(
            date: Date(timeIntervalSince1970: 1_800_000_000),
            memory: WidgetMemory(
                id: "m1",
                caption: "Chegar em casa e encontrar você.",
                dateLabel: "14.07.24",
                collectionName: "Nós dois",
                image: image
            ),
            palette: Season.inverno.palette,
            season: .inverno,
            recipient: "Laura"
        )

        let empty = MemoryEntry(
            date: Date(timeIntervalSince1970: 1_800_000_000),
            memory: nil,
            palette: Season.outono.palette,
            season: .outono,
            recipient: "Laura"
        )

        let directory = testsDirectory.deletingLastPathComponent().appendingPathComponent("snapshots")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        try render(entry, family: .systemSmall, size: CGSize(width: 170, height: 170), name: "widget-pequeno", to: directory)
        try render(entry, family: .systemMedium, size: CGSize(width: 364, height: 170), name: "widget-medio", to: directory)
        try render(entry, family: .systemLarge, size: CGSize(width: 364, height: 382), name: "widget-grande", to: directory)
        try render(empty, family: .systemSmall, size: CGSize(width: 170, height: 170), name: "widget-vazio-pequeno", to: directory)
        try render(empty, family: .systemMedium, size: CGSize(width: 364, height: 170), name: "widget-vazio-medio", to: directory)
    }

    private func render(
        _ entry: MemoryEntry,
        family: WidgetFamily,
        size: CGSize,
        name: String,
        to directory: URL
    ) throws {
        let view = MemoryWidgetContent(entry: entry, family: family)
            .frame(width: size.width, height: size.height)
            .background(
                LinearGradient(
                    colors: [entry.palette.background, entry.palette.backgroundTwo],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

        let renderer = ImageRenderer(content: view)
        renderer.scale = 3
        renderer.isOpaque = true
        let image = try XCTUnwrap(renderer.uiImage)
        let data = try XCTUnwrap(image.pngData())
        try data.write(to: directory.appendingPathComponent("\(name).png"))
        XCTAssertGreaterThan(data.count, 4_000, "snapshot \(name) parece vazio")
    }
}

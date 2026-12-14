import XCTest
@testable import ArquivoVivo

final class ArchiveTests: XCTestCase {
    private func fixture() throws -> Data {
        let bundle = Bundle(for: ArchiveTests.self)
        let url = bundle.url(forResource: "arquivo-teste", withExtension: "avivo")
            ?? bundle.url(forResource: "arquivo-teste", withExtension: "avivo", subdirectory: "Fixtures")
        return try Data(contentsOf: try XCTUnwrap(url))
    }

    func testOpensArchiveProducedByThePWA() throws {
        let payload = try ArchiveCrypto.decrypt(try fixture(), password: "teste12345")

        XCTAssertEqual(payload.content.schema, 1)
        XCTAssertEqual(payload.content.version, 7)
        XCTAssertEqual(payload.content.recipientName, "Laura")
        XCTAssertEqual(payload.content.memories.count, 2)
        XCTAssertEqual(payload.content.memories.first?.caption, "Chegou pelo ar")
        XCTAssertEqual(payload.content.season, .inverno)
        XCTAssertEqual(payload.content.collectionName("c1"), "Nós dois")

        let photo = try XCTUnwrap(payload.photos["p1"])
        XCTAssertEqual(photo.type, "image/jpeg")
        XCTAssertGreaterThan(Data(base64Encoded: photo.b64)?.count ?? 0, 1_000)
    }

    func testWrongPasswordIsRejected() throws {
        XCTAssertThrowsError(try ArchiveCrypto.decrypt(try fixture(), password: "senha-errada")) { error in
            XCTAssertEqual(
                (error as? ArchiveError)?.errorDescription,
                "Senha incorreta (ou arquivo corrompido)."
            )
        }
    }

    func testForeignFileIsRejected() {
        let data = Data("isto não é um arquivo".utf8)
        XCTAssertThrowsError(try ArchiveCrypto.decrypt(data, password: "teste12345")) { error in
            XCTAssertEqual((error as? ArchiveError)?.errorDescription, "Esse arquivo não parece ser um .avivo.")
        }
    }

    func testDateLabels() {
        XCTAssertEqual(DateText.short("2024-07-14"), "14.07.24")
        XCTAssertEqual(DateText.short("2027-01-08"), "08.01.27")
        XCTAssertEqual(DateText.short("qualquer"), "qualquer")
    }
}

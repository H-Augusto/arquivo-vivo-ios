import CommonCrypto
import CryptoKit
import Foundation

enum ArchiveError: LocalizedError {
    case notArchive
    case wrongPassword
    case unsupported
    case crypto
    case storage

    var errorDescription: String? {
        switch self {
        case .notArchive: return "Esse arquivo não parece ser um .avivo."
        case .wrongPassword: return "Senha incorreta (ou arquivo corrompido)."
        case .unsupported: return "O arquivo abriu, mas o conteúdo é de outra versão."
        case .crypto: return "Não foi possível abrir o arquivo neste aparelho."
        case .storage: return "Não foi possível guardar o conteúdo no aparelho."
        }
    }
}

struct ArchiveEnvelope: Decodable {
    struct KDF: Decodable {
        var name: String
        var hash: String
        var iterations: Int
        var salt: String
    }

    struct Cipher: Decodable {
        var name: String
        var iv: String
    }

    var app: String
    var schema: Int
    var kdf: KDF
    var cipher: Cipher
    var data: String
}

struct ArchivePhoto: Decodable {
    var type: String
    var b64: String
}

struct ArchivePayload: Decodable {
    var content: ArchiveContent
    var photos: [String: ArchivePhoto]
}

/// Opens the encrypted .avivo produced by the PWA:
/// PBKDF2-HMAC-SHA256 (250.000 rounds) + AES-GCM, envelope in JSON.
enum ArchiveCrypto {
    static func decrypt(_ data: Data, password: String) throws -> ArchivePayload {
        let envelope: ArchiveEnvelope
        do {
            envelope = try JSONDecoder().decode(ArchiveEnvelope.self, from: data)
        } catch {
            throw ArchiveError.notArchive
        }

        guard envelope.app == "arquivo-vivo",
              envelope.schema == 1,
              envelope.kdf.name.uppercased() == "PBKDF2",
              envelope.cipher.name.uppercased() == "AES-GCM",
              let salt = Data(base64Encoded: envelope.kdf.salt),
              let iv = Data(base64Encoded: envelope.cipher.iv),
              let sealed = Data(base64Encoded: envelope.data),
              sealed.count > 16
        else {
            throw ArchiveError.notArchive
        }

        let key = try deriveKey(password: password, salt: salt, iterations: envelope.kdf.iterations)
        let ciphertext = Data(sealed.prefix(sealed.count - 16))
        let tag = Data(sealed.suffix(16))

        do {
            let box = try AES.GCM.SealedBox(nonce: AES.GCM.Nonce(data: iv), ciphertext: ciphertext, tag: tag)
            let plain = try AES.GCM.open(box, using: key)
            let payload = try JSONDecoder().decode(ArchivePayload.self, from: plain)
            guard payload.content.schema == 1 else { throw ArchiveError.unsupported }
            return payload
        } catch let error as ArchiveError {
            throw error
        } catch {
            throw ArchiveError.wrongPassword
        }
    }

    static func deriveKey(password: String, salt: Data, iterations: Int) throws -> SymmetricKey {
        guard iterations > 0, iterations <= 2_000_000 else { throw ArchiveError.notArchive }

        var derived = Data(count: 32)
        let status: Int32 = derived.withUnsafeMutableBytes { derivedBytes in
            salt.withUnsafeBytes { saltBytes in
                password.withCString { passwordPointer in
                    CCKeyDerivationPBKDF(
                        CCPBKDFAlgorithm(kCCPBKDF2),
                        passwordPointer,
                        password.utf8.count,
                        saltBytes.bindMemory(to: UInt8.self).baseAddress,
                        salt.count,
                        CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                        UInt32(iterations),
                        derivedBytes.bindMemory(to: UInt8.self).baseAddress,
                        32
                    )
                }
            }
        }

        guard status == kCCSuccess else { throw ArchiveError.crypto }
        return SymmetricKey(data: derived)
    }
}

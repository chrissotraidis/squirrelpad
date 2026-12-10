import Foundation

@main
struct SaveTransferTests {
    static func check(_ valid: Bool, _ message: String = "assertion failed") {
        precondition(valid, message)
    }

    static func makeSyntheticSave(seed: UInt8) -> Data {
        var bytes = Data(count: SaveTransfer.saveSize)
        for i in 0..<bytes.count {
            bytes[i] = UInt8((Int(seed) + i * 17) & 0xFF)
        }
        // Guarantee non-blank payload
        bytes[0] = seed == 0 || seed == 0xFF ? 0x42 : seed
        return bytes
    }

    static func main() throws {
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: root) }

        let dataDir = root.appendingPathComponent("Conker", isDirectory: true)
        let romSentinel = dataDir.appendingPathComponent("baserom.us.z64")
        let romBytes = Data("synthetic rom sentinel".utf8)
        try fm.createDirectory(at: dataDir, withIntermediateDirectories: true)
        try romBytes.write(to: romSentinel)

        // 1. No save yet: hasSave is false and export fails cleanly.
        check(!SaveTransfer.hasSave(in: dataDir), "hasSave must be false initially")
        do {
            _ = try SaveTransfer.exportSaveData(from: dataDir)
            fatalError("Export succeeded without a save file")
        } catch let error as SaveTransfer.TransferError {
            check(error == .noSaveToExport, "expected noSaveToExport")
        }

        // 2. First import creates saves/ directory and writes live save atomically without backup.
        let saveA = makeSyntheticSave(seed: 0x11)
        let sourceA = root.appendingPathComponent("iphone-export.eep")
        try saveA.write(to: sourceA)
        let firstImport = try SaveTransfer.importSave(from: sourceA, into: dataDir)
        check(firstImport.destination == SaveTransfer.saveFileURL(in: dataDir))
        check(firstImport.backup == nil, "first import should have no backup")
        check(firstImport.byteCount == SaveTransfer.saveSize)
        check(SaveTransfer.hasSave(in: dataDir))
        check(try Data(contentsOf: firstImport.destination) == saveA)

        // 3. Export returns exact byte-for-byte save data.
        let exported = try SaveTransfer.exportSaveData(from: dataDir)
        check(exported == saveA, "exported bytes must match live save")

        // 4. Reject invalid files and preserve existing live save and ROM untouched.
        func expectReject(_ url: URL, _ expected: SaveTransfer.TransferError? = nil, gameRunning: Bool = false) throws {
            do {
                _ = try SaveTransfer.importSave(from: url, into: dataDir, gameRunning: gameRunning)
                fatalError("Accepted invalid save input: \(url.lastPathComponent)")
            } catch let error as SaveTransfer.TransferError {
                if let expected {
                    check(error == expected, "expected \(expected), got \(error)")
                }
            } catch {
                if expected != nil {
                    fatalError("Unexpected non-TransferError: \(error)")
                }
            }
            check(try Data(contentsOf: firstImport.destination) == saveA, "existing save must survive rejected import")
            check(try Data(contentsOf: romSentinel) == romBytes, "ROM sentinel must survive rejected import")
            check(!fm.fileExists(atPath: SaveTransfer.preImportBackupURL(in: dataDir).path),
                  "rejected import must not create backup")
        }

        // Directory rejected
        try expectReject(root, .invalidFormat)
        // Missing file rejected
        try expectReject(root.appendingPathComponent("missing.bin"))
        // Short file rejected
        let shortFile = root.appendingPathComponent("short.bin")
        try Data(repeating: 0x12, count: 512).write(to: shortFile)
        try expectReject(shortFile, .invalidFormat)
        // Oversized file rejected (e.g. 4 KB or ROM-like file)
        let largeFile = root.appendingPathComponent("large.bin")
        try Data(repeating: 0x34, count: 4096).write(to: largeFile)
        try expectReject(largeFile, .invalidFormat)
        // All-zero 2048-byte file rejected
        let zeroFile = root.appendingPathComponent("zero.bin")
        try Data(repeating: 0x00, count: SaveTransfer.saveSize).write(to: zeroFile)
        try expectReject(zeroFile, .blankSave)
        // All-0xFF 2048-byte file rejected
        let ffFile = root.appendingPathComponent("ff.bin")
        try Data(repeating: 0xFF, count: SaveTransfer.saveSize).write(to: ffFile)
        try expectReject(ffFile, .blankSave)
        // Importing while game is running rejected
        let saveB = makeSyntheticSave(seed: 0x77)
        let sourceB = root.appendingPathComponent("ipad-save.unknownext")
        try saveB.write(to: sourceB)
        try expectReject(sourceB, .gameRunning, gameRunning: true)

        // 5. Valid replacement backs up existing save A and installs save B (arbitrary extension).
        let secondImport = try SaveTransfer.importSave(from: sourceB, into: dataDir)
        check(secondImport.destination == SaveTransfer.saveFileURL(in: dataDir))
        check(secondImport.backup == SaveTransfer.preImportBackupURL(in: dataDir))
        check(try Data(contentsOf: secondImport.destination) == saveB)
        check(try Data(contentsOf: secondImport.backup!) == saveA, "pre-import backup must preserve previous save")
        check(try SaveTransfer.exportSaveData(from: dataDir) == saveB)

        // 6. Reimporting the live file in place is a safe no-op.
        let selfImport = try SaveTransfer.importSave(from: secondImport.destination, into: dataDir)
        check(selfImport.backup == nil)
        check(try Data(contentsOf: secondImport.destination) == saveB)
        check(try Data(contentsOf: SaveTransfer.preImportBackupURL(in: dataDir)) == saveA)

        // 7. Restoring the pre-import backup recovers save A byte-for-byte.
        let restored = try SaveTransfer.restorePreImportBackup(in: dataDir)
        check(restored == secondImport.destination)
        check(try Data(contentsOf: restored) == saveA)
        check(try Data(contentsOf: romSentinel) == romBytes)

        print("PASS: save export, validation, rejection preservation, atomic backup/replace, self-import, backup restore")
    }
}

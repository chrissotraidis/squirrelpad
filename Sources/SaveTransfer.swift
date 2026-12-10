import Foundation

enum SaveTransfer {
    static let saveSize = 2048
    static let saveFilename = "conker.n64.us.1.0.bin"
    static let preImportBackupFilename = "conker.n64.us.1.0.pre-import.bak"
    static let defaultExportFilename = "conker-save.bin"

    enum TransferError: LocalizedError, Equatable {
        case noSaveToExport
        case invalidFormat
        case blankSave
        case unavailable
        case gameRunning

        var errorDescription: String? {
            switch self {
            case .noSaveToExport:
                return "No save file found yet. Start Conker and save in-game first."
            case .invalidFormat:
                return "Choose a 2 KB SquirrelPad or N64 16 Kbit EEPROM save file (.bin or .eep)."
            case .blankSave:
                return "That save file appears blank and has no saved progress."
            case .unavailable:
                return "The file provider did not make the save file available. Try downloading it in Files first."
            case .gameRunning:
                return "Close and reopen SquirrelPad, then open Settings from the launcher before importing a save."
            }
        }
    }

    struct ImportResult: Equatable {
        let destination: URL
        let backup: URL?
        let byteCount: Int
    }

    static func savesDirectory(in dataDirectory: URL) -> URL {
        dataDirectory.appendingPathComponent("saves", isDirectory: true)
    }

    static func saveFileURL(in dataDirectory: URL) -> URL {
        savesDirectory(in: dataDirectory).appendingPathComponent(saveFilename)
    }

    static func preImportBackupURL(in dataDirectory: URL) -> URL {
        savesDirectory(in: dataDirectory).appendingPathComponent(preImportBackupFilename)
    }

    static func hasSave(in dataDirectory: URL) -> Bool {
        let url = saveFileURL(in: dataDirectory)
        guard let values = try? url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey]),
              values.isRegularFile == true,
              values.fileSize == saveSize else {
            return false
        }
        return true
    }

    static func saveModifiedDate(in dataDirectory: URL) -> Date? {
        guard hasSave(in: dataDirectory) else { return nil }
        let url = saveFileURL(in: dataDirectory)
        return (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
    }

    static func validateSaveData(_ data: Data) throws {
        guard data.count == saveSize else {
            throw TransferError.invalidFormat
        }
        let hasProgressByte = data.contains { $0 != 0x00 && $0 != 0xFF }
        guard hasProgressByte else {
            throw TransferError.blankSave
        }
    }

    static func exportSaveData(from dataDirectory: URL) throws -> Data {
        let source = saveFileURL(in: dataDirectory)
        guard FileManager.default.fileExists(atPath: source.path) else {
            throw TransferError.noSaveToExport
        }
        var coordinationError: NSError?
        var result: Result<Data, Error>?
        NSFileCoordinator().coordinate(readingItemAt: source, options: .withoutChanges,
                                       error: &coordinationError) { url in
            result = Result {
                let values = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
                guard values.isRegularFile == true, values.fileSize == saveSize else {
                    throw TransferError.invalidFormat
                }
                let data = try Data(contentsOf: url)
                guard data.count == saveSize else {
                    throw TransferError.invalidFormat
                }
                return data
            }
        }
        if let error = coordinationError { throw error }
        guard let result else { throw TransferError.unavailable }
        return try result.get()
    }

    // Run away from the main actor: a Files provider may need to download the
    // selection before it can be read. Keep access and coordination alive until
    // the validated bytes have been copied atomically into our saves directory.
    static func importSave(from source: URL, into dataDirectory: URL, gameRunning: Bool = false) throws -> ImportResult {
        guard !gameRunning else {
            throw TransferError.gameRunning
        }
        let scoped = source.startAccessingSecurityScopedResource()
        defer { if scoped { source.stopAccessingSecurityScopedResource() } }
        var coordinationError: NSError?
        var result: Result<ImportResult, Error>?
        NSFileCoordinator().coordinate(readingItemAt: source, options: .withoutChanges,
                                       error: &coordinationError) { url in
            result = Result {
                let values = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
                guard values.isRegularFile == true, values.fileSize == saveSize else {
                    throw TransferError.invalidFormat
                }
                let data = try Data(contentsOf: url)
                try validateSaveData(data)

                let savesDir = savesDirectory(in: dataDirectory)
                try FileManager.default.createDirectory(at: savesDir, withIntermediateDirectories: true)
                let destination = saveFileURL(in: dataDirectory)

                if source.standardizedFileURL == destination.standardizedFileURL {
                    return ImportResult(destination: destination, backup: nil, byteCount: data.count)
                }

                var backupURL: URL?
                if FileManager.default.fileExists(atPath: destination.path) {
                    let existingValues = try? destination.resourceValues(forKeys: [.isRegularFileKey])
                    if existingValues?.isRegularFile == true {
                        let existingData = try Data(contentsOf: destination)
                        let backup = preImportBackupURL(in: dataDirectory)
                        try existingData.write(to: backup, options: .atomic)
                        backupURL = backup
                    }
                }

                try data.write(to: destination, options: .atomic)
                return ImportResult(destination: destination, backup: backupURL, byteCount: data.count)
            }
        }
        if let error = coordinationError { throw error }
        guard let result else { throw TransferError.unavailable }
        return try result.get()
    }

    static func restorePreImportBackup(in dataDirectory: URL, gameRunning: Bool = false) throws -> URL {
        guard !gameRunning else {
            throw TransferError.gameRunning
        }
        let backup = preImportBackupURL(in: dataDirectory)
        guard FileManager.default.fileExists(atPath: backup.path) else {
            throw TransferError.noSaveToExport
        }
        let values = try backup.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        guard values.isRegularFile == true, values.fileSize == saveSize else {
            throw TransferError.invalidFormat
        }
        let data = try Data(contentsOf: backup)
        guard data.count == saveSize else {
            throw TransferError.invalidFormat
        }
        let destination = saveFileURL(in: dataDirectory)
        try data.write(to: destination, options: .atomic)
        return destination
    }
}

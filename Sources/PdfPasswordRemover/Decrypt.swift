import Foundation

public enum PdfUnlockError: Error {
    case invalidPasswordFormat, decryptionFailed, unsupportedPlatform, missingEngine
}

public func decryptPDF(file: URL, password: String) throws -> Data {
    #if os(Linux) && arch(arm64)
    guard !password.utf8.contains(where: { [0, 10, 13].contains($0) }) else {
        throw PdfUnlockError.invalidPasswordFormat
    }
    let process = Process()
    let input = Pipe()
    let output = Pipe()
    guard let engine = Bundle.module.url(forResource: "qpdf", withExtension: nil, subdirectory: "Engine") else {
        throw PdfUnlockError.missingEngine
    }
    process.executableURL = engine
    process.arguments = ["--warning-exit-0", "--password-file=-", "--decrypt",
                         file.standardizedFileURL.path, "-"]
    process.standardInput = input
    process.standardOutput = output
    process.standardError = FileHandle.nullDevice
    try process.run()
    try input.fileHandleForWriting.write(contentsOf: Data((password + "\n").utf8))
    try input.fileHandleForWriting.close()
    let bytes = output.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else { throw PdfUnlockError.decryptionFailed }
    return bytes
    #else
    throw PdfUnlockError.unsupportedPlatform
    #endif
}

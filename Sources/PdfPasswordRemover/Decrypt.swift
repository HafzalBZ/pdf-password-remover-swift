import Foundation

public enum PdfUnlockError: Error {
    case invalidPasswordFormat, decryptionFailed
}

public func decryptPDF(file: URL, password: String) throws -> Data {
    guard !password.utf8.contains(where: { [0, 10, 13].contains($0) }) else {
        throw PdfUnlockError.invalidPasswordFormat
    }
    let process = Process()
    let input = Pipe()
    let output = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = ["qpdf", "--warning-exit-0", "--password-file=-", "--decrypt",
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
}

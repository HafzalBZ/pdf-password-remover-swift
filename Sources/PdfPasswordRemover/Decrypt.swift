import Foundation

public enum PdfUnlockError: Error {
    case invalidPasswordFormat, decryptionFailed, unsupportedPlatform, missingEngine
}

public func decryptPDF(file: URL, password: String) throws -> Data {
    #if ((os(Linux) || os(macOS)) && (arch(arm64) || arch(x86_64))) || (os(Windows) && arch(x86_64))
    guard !password.utf8.contains(where: { [0, 10, 13].contains($0) }) else {
        throw PdfUnlockError.invalidPasswordFormat
    }
    let process = Process()
    let input = Pipe()
    let output = Pipe()
    #if os(Windows)
    let binary = "qpdf.exe"
    let assets = "Engine/windows-x86_64"
    #elseif os(macOS) && arch(arm64)
    let binary = "qpdf"
    let assets = "Engine/macos-arm64/bin"
    #elseif os(macOS) && arch(x86_64)
    let binary = "qpdf"
    let assets = "Engine/macos-x86_64/bin"
    #elseif arch(arm64)
    let binary = "qpdf"
    let assets = "Engine"
    #else
    let binary = "qpdf-x86_64"
    let assets = "Engine"
    #endif
    guard let engine = Bundle.module.url(forResource: binary, withExtension: nil, subdirectory: assets) else {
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

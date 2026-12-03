import Foundation
import PdfPasswordRemover
do {
    let args = CommandLine.arguments
    let bytes = try decryptPDF(file: URL(fileURLWithPath: args[1]), password: args[2])
    try FileHandle.standardOutput.write(contentsOf: bytes)
} catch {
    exit(1)
}

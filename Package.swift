// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PdfPasswordRemover",
    platforms: [.macOS(.v13)],
    products: [.library(name: "PdfPasswordRemover", targets: ["PdfPasswordRemover"])],
    targets: [.target(name: "PdfPasswordRemover"), .executableTarget(name: "smoke", dependencies: ["PdfPasswordRemover"])]
)

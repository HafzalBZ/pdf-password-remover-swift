# PDF Password Remover for Swift

By HafzalBZ. Call `decryptPDF(file:password:)` with a local PDF path or file handle and its password.
It returns the unlocked PDF as bytes. Use it only with documents you are authorized to decrypt.

This build includes a standalone QPDF executable for Linux ARM64.
The package launches its bundled engine and passes passwords through standard
input. Passwords containing carriage returns, line feeds, or NUL are rejected.
The optional Docker checks run without a system QPDF installation.

Pass the password obtained from your caller:

```swift
let unlocked = try decryptPDF(file: URL(fileURLWithPath: "protected.pdf"), password: password)
```

Run the optional container checks:

```sh
docker build --platform linux/arm64 -t pdf-password-remover-swift .
docker run --rm --network none pdf-password-remover-swift
```

Rebuild the bundled engine:

```sh
docker build --platform linux/arm64 -f Dockerfile.qpdf --output type=local,dest=Sources/PdfPasswordRemover/Engine .
```

The engine directory records the upstream release and binary checksum.

[Browser edition](https://hafzalbz.github.io/pdf-password-remover/)

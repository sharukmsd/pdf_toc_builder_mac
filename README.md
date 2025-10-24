# PDFTOCBuilder

A Swift Package Manager (SPM) library for adding table of contents to PDF files on macOS.

## Requirements

- macOS 11.0+
- Swift 5.9+
- Xcode 15+

## Installation

### Swift Package Manager

Add this package to your Xcode project:

1. In Xcode, go to **File** → **Add Package Dependencies**
2. Enter the repository URL: `https://github.com/yourusername/pdf_toc_builder_mac`
3. Select the version and add to your target

Or add it directly to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/pdf_toc_builder_mac", from: "1.0.0")
]
```

## Usage

```swift
import PDFTOCBuilder

// Create an instance of the builder
let builder = PDFTOCBuilder()

// Add table of contents to a PDF with default heading size (20pt)
do {
    let inputURL = URL(fileURLWithPath: "/path/to/input.pdf")
    let outputURL = URL(fileURLWithPath: "/path/to/output.pdf")
    
    let output = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
    print("TOC added successfully: \(output)")
} catch {
    print("Error adding TOC: \(error)")
}

// Add table of contents with custom heading size
do {
    let inputURL = URL(fileURLWithPath: "/path/to/input.pdf")
    let outputURL = URL(fileURLWithPath: "/path/to/output.pdf")
    
    // Use 24pt font size for headings
    let output = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL, headingSize: 24.0)
    print("TOC added successfully: \(output)")
} catch {
    print("Error adding TOC: \(error)")
}
```

## Heading Size Configuration

The package allows you to specify the font size for headings that should be considered for the table of contents:

- **Default**: 20pt (if no heading size is specified)
- **Custom**: Any positive number representing the font size in points
- **Usage**: Pass the `headingSize` parameter to `addTableOfContents(to:saveTo:headingSize:)`

## Architecture Detection

The package automatically detects whether it's running on Intel or Apple Silicon Macs and uses the appropriate binary:

- **Apple Silicon**: Uses `pdf_toc_builder_arm64`
- **Intel**: Uses `pdf_toc_builder_x86_64`

## Logging

The package uses `os.log` for logging. You can view logs in Console.app by filtering for the subsystem `com.pdfTOCBuilder`.

## Binary Requirements

**Important**: This package requires the PDF TOC builder binaries to be included in your app bundle. The package expects to find:

- `pdf_toc_builder_arm64` (for Apple Silicon Macs)
- `pdf_toc_builder_x86_64` (for Intel Macs)

These binaries should be added to your app's bundle resources.

## Error Handling

The package throws errors in the following cases:

- Process execution fails
- Binary not found in bundle
- Non-zero exit code from the PDF TOC builder process

## License

[Add your license here]

## Contributing

[Add contribution guidelines here]

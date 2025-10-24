import Foundation

/// A Swift Package for building table of contents in PDF files
public class PDFTOCBuilder {
    
    /// Adds a table of contents to a PDF file
    /// - Parameters:
    ///   - inputURL: The URL of the input PDF file
    ///   - outputURL: The URL where the output PDF with TOC should be saved
    ///   - headingSize: The font size for headings to be considered for TOC (default: 20pt)
    /// - Returns: The output from the PDF TOC builder process
    /// - Throws: An error if the process fails
    public func addTableOfContents(to inputURL: URL, saveTo outputURL: URL, headingSize: Double = 20.0) async throws -> String {
        RLogger.log(#function)
        
        let process = Process()
        let architecture = MacArchitecture.current()
        let binaryName: String
        
        switch architecture {
        case .appleSilicon:
            binaryName = "pdf_toc_builder_arm64"
        case .intel:
            binaryName = "pdf_toc_builder_x86_64"
        case .unknown:
            throw NSError(
                domain: "PDFTOCBuilder",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: "Unknown Mac architecture - cannot determine appropriate binary"]
            )
        }
        
        // For SPM, we need to use Bundle.main instead of Bundle.module
        guard let executableURL = Bundle.main.url(forResource: binaryName, withExtension: nil) else {
            throw NSError(
                domain: "PDFTOCBuilder",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Binary \(binaryName) not found in bundle"]
            )
        }
        
        process.executableURL = executableURL
        process.arguments = [
            "-i", "\(inputURL.path)",
            "-o", "\(outputURL.path)",
            "--min-font-size", "\(headingSize)",
            "-v"
        ]
        
        // capture logs
        let outputPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = outputPipe
        
        return try await withCheckedThrowingContinuation { continuation in
            do {
                process.terminationHandler = { proc in
                    let data = outputPipe.fileHandleForReading.readDataToEndOfFile()
                    let output = String(data: data, encoding: .utf8) ?? ""
                    if proc.terminationStatus == 0 {
                        continuation.resume(returning: output)
                    } else {
                        let error = NSError(
                            domain: "PDFTOCBuilder",
                            code: Int(proc.terminationStatus),
                            userInfo: [NSLocalizedDescriptionKey: "PDFTOCBuilder --> Process exited with code \(proc.terminationStatus)"]
                        )
                        continuation.resume(throwing: error)
                    }
                }

                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

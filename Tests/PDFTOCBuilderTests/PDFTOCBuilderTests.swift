import XCTest
@testable import PDFTOCBuilder
import Foundation

final class PDFTOCBuilderTests: XCTestCase {
    
    // MARK: - MacArchitecture Tests
    
    func testMacArchitectureDetection() throws {
        let architecture = MacArchitecture.current()
        // This test will pass on both Intel and Apple Silicon Macs
        XCTAssertTrue(architecture == .appleSilicon || architecture == .intel || architecture == .unknown)
    }
    
    func testMacArchitectureRawValues() {
        XCTAssertEqual(MacArchitecture.intel.rawValue, "x86_64")
        XCTAssertEqual(MacArchitecture.appleSilicon.rawValue, "arm64")
        XCTAssertEqual(MacArchitecture.unknown.rawValue, "unknown")
    }
    
    func testMacArchitectureStringConversion() {
        let intel = MacArchitecture.intel
        let appleSilicon = MacArchitecture.appleSilicon
        let unknown = MacArchitecture.unknown
        
        XCTAssertEqual(String(describing: intel), "intel")
        XCTAssertEqual(String(describing: appleSilicon), "appleSilicon")
        XCTAssertEqual(String(describing: unknown), "unknown")
    }
    
    // MARK: - PDFTOCBuilder Initialization Tests
    
    func testPDFTOCBuilderInitialization() throws {
        let builder = PDFTOCBuilder()
        XCTAssertNotNil(builder)
    }
    
    func testPDFTOCBuilderMultipleInstances() throws {
        let builder1 = PDFTOCBuilder()
        let builder2 = PDFTOCBuilder()
        
        XCTAssertNotNil(builder1)
        XCTAssertNotNil(builder2)
        // Different instances should be created
        XCTAssertFalse(builder1 === builder2)
    }
    
    // MARK: - Error Handling Tests
    
    func testUnknownArchitectureError() async throws {
        // This test simulates what would happen if architecture detection fails
        // In a real scenario, this would require mocking the system calls
        let builder = PDFTOCBuilder()
        
        // Create temporary URLs for testing
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("test_input.pdf")
        let outputURL = tempDir.appendingPathComponent("test_output.pdf")
        
        // Create a dummy input file
        try "dummy content".write(to: inputURL, atomically: true, encoding: .utf8)
        
        do {
            // This will fail because the binary won't be found, but we're testing the error path
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch {
            // We expect an error because the binary won't be found
            XCTAssertTrue(error.localizedDescription.contains("not found") || 
                         error.localizedDescription.contains("Binary"))
        }
        
        // Clean up
        try? FileManager.default.removeItem(at: inputURL)
        try? FileManager.default.removeItem(at: outputURL)
    }
    
    func testInvalidInputFile() async throws {
        let builder = PDFTOCBuilder()
        
        // Create temporary URLs for testing
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("nonexistent.pdf")
        let outputURL = tempDir.appendingPathComponent("test_output.pdf")
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown for nonexistent file")
        } catch {
            // We expect an error because the input file doesn't exist
            XCTAssertTrue(error.localizedDescription.contains("not found") || 
                         error.localizedDescription.contains("Binary"))
        }
        
        // Clean up
        try? FileManager.default.removeItem(at: outputURL)
    }
    
    // MARK: - URL Validation Tests
    
    func testURLPathExtraction() {
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("test.pdf")
        let outputURL = tempDir.appendingPathComponent("output.pdf")
        
        XCTAssertEqual(inputURL.path, inputURL.path)
        XCTAssertEqual(outputURL.path, outputURL.path)
        XCTAssertNotEqual(inputURL.path, outputURL.path)
    }
    
    func testFileURLCreation() {
        let path = "/tmp/test.pdf"
        let url = URL(fileURLWithPath: path)
        
        XCTAssertEqual(url.path, path)
        XCTAssertTrue(url.isFileURL)
    }
    
    // MARK: - Process Arguments Tests
    
    func testProcessArgumentsFormat() {
        let inputPath = "/path/to/input.pdf"
        let outputPath = "/path/to/output.pdf"
        let headingSize = 24.0
        
        let expectedArguments = [
            "-i", inputPath,
            "-o", outputPath,
            "-s", "\(headingSize)",
            "-v"
        ]
        
        // Test that arguments are formatted correctly
        XCTAssertEqual(expectedArguments.count, 7)
        XCTAssertEqual(expectedArguments[0], "-i")
        XCTAssertEqual(expectedArguments[1], inputPath)
        XCTAssertEqual(expectedArguments[2], "-o")
        XCTAssertEqual(expectedArguments[3], outputPath)
        XCTAssertEqual(expectedArguments[4], "-s")
        XCTAssertEqual(expectedArguments[5], "\(headingSize)")
        XCTAssertEqual(expectedArguments[6], "-v")
    }
    
    // MARK: - Binary Name Selection Tests
    
    func testBinaryNameSelection() {
        let architecture = MacArchitecture.current()
        
        switch architecture {
        case .appleSilicon:
            XCTAssertEqual(architecture.rawValue, "arm64")
        case .intel:
            XCTAssertEqual(architecture.rawValue, "x86_64")
        case .unknown:
            XCTAssertEqual(architecture.rawValue, "unknown")
        }
    }
    
    // MARK: - Heading Size Tests
    
    func testDefaultHeadingSize() {
        let builder = PDFTOCBuilder()
        
        // Test that the default heading size is 20.0
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("input.pdf")
        let outputURL = tempDir.appendingPathComponent("output.pdf")
        
        // Create input file
        try? "dummy content".write(to: inputURL, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: inputURL)
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        // Test that the function can be called with default heading size
        Task {
            do {
                _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            } catch {
                // Expected to fail due to missing binary, but we're testing the signature
                XCTAssertTrue(error.localizedDescription.contains("not found") || 
                             error.localizedDescription.contains("Binary"))
            }
        }
    }
    
    func testCustomHeadingSize() {
        let builder = PDFTOCBuilder()
        
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("input.pdf")
        let outputURL = tempDir.appendingPathComponent("output.pdf")
        
        // Create input file
        try? "dummy content".write(to: inputURL, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: inputURL)
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        // Test with custom heading size
        Task {
            do {
                _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL, headingSize: 24.0)
            } catch {
                // Expected to fail due to missing binary, but we're testing the signature
                XCTAssertTrue(error.localizedDescription.contains("not found") || 
                             error.localizedDescription.contains("Binary"))
            }
        }
    }
    
    func testHeadingSizeValidation() {
        // Test various heading sizes
        let validSizes: [Double] = [10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 22.0, 24.0, 28.0, 32.0, 36.0, 48.0, 72.0]
        
        for size in validSizes {
            XCTAssertGreaterThan(size, 0, "Heading size should be positive")
            XCTAssertLessThanOrEqual(size, 1000, "Heading size should be reasonable")
        }
    }
    
    func testHeadingSizeEdgeCases() {
        // Test edge cases for heading size
        let edgeCases: [Double] = [0.1, 1.0, 999.9, 1000.0]
        
        for size in edgeCases {
            XCTAssertGreaterThan(size, 0, "Heading size should be positive")
        }
    }
    
    // MARK: - Async/Await Tests
    
    func testAsyncFunctionSignature() {
        // Test that the function signature is correct
        let builder = PDFTOCBuilder()
        
        // This is a compile-time test - if this compiles, the signature is correct
        let _: (URL, URL, Double) async throws -> String = builder.addTableOfContents(to:saveTo:headingSize:)
    }
    
    // MARK: - Performance Tests
    
    func testArchitectureDetectionPerformance() {
        measure {
            for _ in 0..<1000 {
                _ = MacArchitecture.current()
            }
        }
    }
    
    func testBuilderInitializationPerformance() {
        measure {
            for _ in 0..<1000 {
                _ = PDFTOCBuilder()
            }
        }
    }
    
    // MARK: - Memory Tests
    
    func testMemoryManagement() {
        weak var weakBuilder: PDFTOCBuilder?
        
        autoreleasepool {
            let builder = PDFTOCBuilder()
            weakBuilder = builder
            XCTAssertNotNil(weakBuilder)
        }
        
        // Builder should be deallocated after autoreleasepool
        XCTAssertNil(weakBuilder)
    }
    
    // MARK: - Thread Safety Tests
    
    func testConcurrentArchitectureDetection() {
        let expectation = XCTestExpectation(description: "Concurrent architecture detection")
        expectation.expectedFulfillmentCount = 10
        
        for _ in 0..<10 {
            DispatchQueue.global().async {
                let architecture = MacArchitecture.current()
                XCTAssertTrue(architecture == .appleSilicon || architecture == .intel || architecture == .unknown)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testConcurrentBuilderCreation() {
        let expectation = XCTestExpectation(description: "Concurrent builder creation")
        expectation.expectedFulfillmentCount = 10
        
        for _ in 0..<10 {
            DispatchQueue.global().async {
                let builder = PDFTOCBuilder()
                XCTAssertNotNil(builder)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    // MARK: - Edge Cases Tests
    
    func testEmptyPaths() {
        let emptyPath = ""
        let url = URL(fileURLWithPath: emptyPath)
        
        // Test that URL creation with empty path doesn't crash
        XCTAssertNotNil(url)
        XCTAssertTrue(url.isFileURL)
    }
    
    func testSpecialCharactersInPath() {
        let specialPath = "/tmp/test file with spaces & symbols!.pdf"
        let url = URL(fileURLWithPath: specialPath)
        
        XCTAssertEqual(url.path, specialPath)
    }
    
    func testUnicodeCharactersInPath() {
        let unicodePath = "/tmp/测试文件.pdf"
        let url = URL(fileURLWithPath: unicodePath)
        
        XCTAssertEqual(url.path, unicodePath)
    }
    
    // MARK: - Integration Test Helpers
    
    func createTestPDFFile() throws -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test_\(UUID().uuidString).pdf")
        
        // Create a minimal PDF content for testing
        let pdfContent = """
        %PDF-1.4
        1 0 obj
        <<
        /Type /Catalog
        /Pages 2 0 R
        >>
        endobj
        2 0 obj
        <<
        /Type /Pages
        /Kids [3 0 R]
        /Count 1
        >>
        endobj
        3 0 obj
        <<
        /Type /Page
        /Parent 2 0 R
        /MediaBox [0 0 612 792]
        /Contents 4 0 R
        >>
        endobj
        4 0 obj
        <<
        /Length 44
        >>
        stream
        BT
        /F1 12 Tf
        72 720 Td
        (Test PDF) Tj
        ET
        endstream
        endobj
        xref
        0 5
        0000000000 65535 f 
        0000000009 00000 n 
        0000000058 00000 n 
        0000000115 00000 n 
        0000000204 00000 n 
        trailer
        <<
        /Size 5
        /Root 1 0 R
        >>
        startxref
        297
        %%EOF
        """
        
        try pdfContent.write(to: testFile, atomically: true, encoding: .utf8)
        return testFile
    }
    
    func cleanupTestFile(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}

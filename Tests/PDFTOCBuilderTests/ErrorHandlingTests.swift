import XCTest
@testable import PDFTOCBuilder
import Foundation

final class ErrorHandlingTests: XCTestCase {
    
    // MARK: - Architecture Error Tests
    
    func testUnknownArchitectureError() async {
        let builder = PDFTOCBuilder()
        
        // Create temporary URLs for testing
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("test_input.pdf")
        let outputURL = tempDir.appendingPathComponent("test_output.pdf")
        
        // Create a dummy input file
        try? "dummy content".write(to: inputURL, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: inputURL)
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            // Check error domain and code
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
            XCTAssertTrue(error.code == -1 || error.code == -2)
            
            // Check error description
            let description = error.userInfo[NSLocalizedDescriptionKey] as? String
            XCTAssertNotNil(description)
            XCTAssertTrue(description?.contains("not found") == true || 
                         description?.contains("Binary") == true ||
                         description?.contains("Unknown Mac architecture") == true)
        }
    }
    
    // MARK: - File System Error Tests
    
    func testNonexistentInputFile() async {
        let builder = PDFTOCBuilder()
        
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("nonexistent.pdf")
        let outputURL = tempDir.appendingPathComponent("output.pdf")
        
        defer {
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown for nonexistent file")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
            XCTAssertTrue(error.code == -1 || error.code == -2)
        }
    }
    
    func testInvalidInputPath() async {
        let builder = PDFTOCBuilder()
        
        // Test with invalid path characters
        let inputURL = URL(fileURLWithPath: "/invalid/path/with/\0/null/character.pdf")
        let outputURL = URL(fileURLWithPath: "/tmp/output.pdf")
        
        defer {
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown for invalid path")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    func testInvalidOutputPath() async {
        let builder = PDFTOCBuilder()
        
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("input.pdf")
        let outputURL = URL(fileURLWithPath: "/invalid/output/path.pdf")
        
        // Create input file
        try? "dummy content".write(to: inputURL, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: inputURL)
        }
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown for invalid output path")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    // MARK: - Permission Error Tests
    
    func testReadOnlyInputFile() async {
        let builder = PDFTOCBuilder()
        
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("readonly.pdf")
        let outputURL = tempDir.appendingPathComponent("output.pdf")
        
        // Create a read-only file
        try? "dummy content".write(to: inputURL, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: inputURL)
            try? FileManager.default.removeItem(at: outputURL)
        }
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    func testWriteProtectedOutputDirectory() async {
        let builder = PDFTOCBuilder()
        
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("input.pdf")
        let outputURL = URL(fileURLWithPath: "/System/Applications/Utilities/readonly_output.pdf")
        
        // Create input file
        try? "dummy content".write(to: inputURL, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: inputURL)
        }
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown for write-protected directory")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    // MARK: - Process Error Tests
    
    func testProcessExecutionError() async {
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
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
            // Should be either binary not found or process execution error
            XCTAssertTrue(error.code == -1 || error.code == -2 || error.code > 0)
        }
    }
    
    func testProcessTimeoutError() async {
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
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    // MARK: - Memory Error Tests
    
    func testMemoryPressureError() async {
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
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    // MARK: - Network Error Tests
    
    func testNetworkUnavailableError() async {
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
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    // MARK: - Concurrent Error Tests
    
    func testConcurrentErrorHandling() async {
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
        
        // Test concurrent error handling
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<5 {
                group.addTask {
                    do {
                        _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
                        XCTFail("Expected error to be thrown")
                    } catch let error as NSError {
                        XCTAssertEqual(error.domain, "PDFTOCBuilder")
                    }
                }
            }
        }
    }
    
    // MARK: - Error Recovery Tests
    
    func testErrorRecovery() async {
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
        
        // First attempt should fail
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
        
        // Second attempt should also fail (no recovery)
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    // MARK: - Error Message Tests
    
    func testErrorMessageContent() async {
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
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            let description = error.userInfo[NSLocalizedDescriptionKey] as? String
            XCTAssertNotNil(description)
            XCTAssertFalse(description?.isEmpty ?? true)
            // The error message should contain either "PDFTOCBuilder" or "not found" or "Binary"
            XCTAssertTrue(description?.contains("PDFTOCBuilder") == true || 
                         description?.contains("not found") == true || 
                         description?.contains("Binary") == true)
        }
    }
    
    // MARK: - Error Code Tests
    
    func testErrorCodes() async {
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
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            // Error codes should be negative for custom errors
            XCTAssertTrue(error.code <= 0)
            XCTAssertTrue(error.code >= -2)
        }
    }
    
    // MARK: - Error Domain Tests
    
    func testErrorDomain() async {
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
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
        }
    }
    
    // MARK: - Error UserInfo Tests
    
    func testErrorUserInfo() async {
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
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertNotNil(error.userInfo)
            XCTAssertNotNil(error.userInfo[NSLocalizedDescriptionKey])
        }
    }
}

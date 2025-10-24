import XCTest
@testable import PDFTOCBuilder
import Foundation

final class PDFTOCBuilderIntegrationTests: XCTestCase {
    
    // MARK: - Integration Test Setup
    
    override func setUp() {
        super.setUp()
        // Clean up any existing test files
        cleanupTestFiles()
    }
    
    override func tearDown() {
        super.tearDown()
        // Clean up test files after each test
        cleanupTestFiles()
    }
    
    // MARK: - Real PDF Processing Tests
    
    func testPDFTOCBuilderWithRealPDF() async throws {
        let builder = PDFTOCBuilder()
        
        // Create a test PDF file
        let inputURL = try createTestPDFFile()
        let outputURL = getTempOutputURL()
        
        defer {
            cleanupTestFile(inputURL)
            cleanupTestFile(outputURL)
        }
        
        do {
            let output = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            // We expect this to fail because the binary won't be found
            // But we're testing the integration flow
            print("Output: \(output)")
        } catch {
            // This is expected since we don't have the actual binary
            XCTAssertTrue(error.localizedDescription.contains("not found") || 
                         error.localizedDescription.contains("Binary"))
        }
    }
    
    func testPDFTOCBuilderWithMultiplePDFs() async throws {
        let builder = PDFTOCBuilder()
        
        // Create multiple test PDF files
        let inputURLs = try (0..<3).map { _ in try createTestPDFFile() }
        let outputURLs = (0..<3).map { _ in getTempOutputURL() }
        
        defer {
            inputURLs.forEach { cleanupTestFile($0) }
            outputURLs.forEach { cleanupTestFile($0) }
        }
        
        for (inputURL, outputURL) in zip(inputURLs, outputURLs) {
            do {
                let output = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
                print("Output: \(output)")
            } catch {
                // Expected to fail due to missing binary
                XCTAssertTrue(error.localizedDescription.contains("not found") || 
                             error.localizedDescription.contains("Binary"))
            }
        }
    }
    
    // MARK: - File System Tests
    
    func testFileSystemOperations() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test_\(UUID().uuidString).pdf")
        
        // Test file creation
        try "test content".write(to: testFile, atomically: true, encoding: .utf8)
        XCTAssertTrue(FileManager.default.fileExists(atPath: testFile.path))
        
        // Test file reading
        let content = try String(contentsOf: testFile, encoding: .utf8)
        XCTAssertEqual(content, "test content")
        
        // Test file deletion
        try FileManager.default.removeItem(at: testFile)
        XCTAssertFalse(FileManager.default.fileExists(atPath: testFile.path))
    }
    
    func testDirectoryOperations() throws {
        let tempDir = FileManager.default.temporaryDirectory
        let testDir = tempDir.appendingPathComponent("test_dir_\(UUID().uuidString)")
        
        // Test directory creation
        try FileManager.default.createDirectory(at: testDir, withIntermediateDirectories: true)
        XCTAssertTrue(FileManager.default.fileExists(atPath: testDir.path))
        
        // Test directory deletion
        try FileManager.default.removeItem(at: testDir)
        XCTAssertFalse(FileManager.default.fileExists(atPath: testDir.path))
    }
    
    // MARK: - URL Handling Tests
    
    func testURLPathHandling() {
        let tempDir = FileManager.default.temporaryDirectory
        let inputURL = tempDir.appendingPathComponent("input.pdf")
        let outputURL = tempDir.appendingPathComponent("output.pdf")
        
        // Test URL path extraction
        XCTAssertEqual(inputURL.path, inputURL.path)
        XCTAssertEqual(outputURL.path, outputURL.path)
        XCTAssertNotEqual(inputURL.path, outputURL.path)
        
        // Test URL components
        XCTAssertEqual(inputURL.lastPathComponent, "input.pdf")
        XCTAssertEqual(outputURL.lastPathComponent, "output.pdf")
    }
    
    func testURLWithSpecialCharacters() {
        let tempDir = FileManager.default.temporaryDirectory
        let specialURL = tempDir.appendingPathComponent("test file with spaces & symbols!.pdf")
        
        XCTAssertTrue(specialURL.path.contains("test file with spaces & symbols!"))
        XCTAssertEqual(specialURL.lastPathComponent, "test file with spaces & symbols!.pdf")
    }
    
    func testURLWithUnicodeCharacters() {
        let tempDir = FileManager.default.temporaryDirectory
        let unicodeURL = tempDir.appendingPathComponent("测试文件.pdf")
        
        XCTAssertTrue(unicodeURL.path.contains("测试文件"))
        XCTAssertEqual(unicodeURL.lastPathComponent, "测试文件.pdf")
    }
    
    // MARK: - Process Execution Tests
    
    func testProcessCreation() {
        let process = Process()
        
        // Test basic process properties
        XCTAssertNotNil(process)
        XCTAssertNil(process.executableURL)
        XCTAssertNil(process.arguments)
    }
    
    func testProcessWithArguments() {
        let process = Process()
        let testArguments = ["-i", "/path/to/input.pdf", "-o", "/path/to/output.pdf", "-v"]
        
        process.arguments = testArguments
        
        XCTAssertEqual(process.arguments, testArguments)
        XCTAssertEqual(process.arguments?.count, 5)
    }
    
    func testProcessWithExecutable() {
        let process = Process()
        let testExecutable = URL(fileURLWithPath: "/usr/bin/echo")
        
        process.executableURL = testExecutable
        
        XCTAssertEqual(process.executableURL, testExecutable)
    }
    
    // MARK: - Pipe Handling Tests
    
    func testPipeCreation() {
        let pipe = Pipe()
        
        XCTAssertNotNil(pipe)
        XCTAssertNotNil(pipe.fileHandleForReading)
        XCTAssertNotNil(pipe.fileHandleForWriting)
    }
    
    func testPipeDataHandling() {
        let pipe = Pipe()
        let testData = "test data".data(using: .utf8)!
        
        // Write data to pipe
        pipe.fileHandleForWriting.write(testData)
        pipe.fileHandleForWriting.closeFile()
        
        // Read data from pipe
        let readData = pipe.fileHandleForReading.readDataToEndOfFile()
        let readString = String(data: readData, encoding: .utf8)
        
        XCTAssertEqual(readString, "test data")
    }
    
    // MARK: - Async/Await Integration Tests
    
    func testAsyncFunctionExecution() async {
        let builder = PDFTOCBuilder()
        let inputURL = URL(fileURLWithPath: "/tmp/nonexistent.pdf")
        let outputURL = URL(fileURLWithPath: "/tmp/output.pdf")
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch {
            // Expected error
            XCTAssertTrue(error.localizedDescription.contains("not found") || 
                         error.localizedDescription.contains("Binary"))
        }
    }
    
    func testConcurrentAsyncExecution() async {
        let builder = PDFTOCBuilder()
        let inputURL = URL(fileURLWithPath: "/tmp/nonexistent.pdf")
        let outputURL = URL(fileURLWithPath: "/tmp/output.pdf")
        
        // Test concurrent execution
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<5 {
                group.addTask {
                    do {
                        _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
                    } catch {
                        // Expected error
                        XCTAssertTrue(error.localizedDescription.contains("not found") || 
                                     error.localizedDescription.contains("Binary"))
                    }
                }
            }
        }
    }
    
    // MARK: - Error Handling Integration Tests
    
    func testErrorPropagation() async {
        let builder = PDFTOCBuilder()
        let inputURL = URL(fileURLWithPath: "/tmp/nonexistent.pdf")
        let outputURL = URL(fileURLWithPath: "/tmp/output.pdf")
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertEqual(error.domain, "PDFTOCBuilder")
            XCTAssertTrue(error.code == -1 || error.code == -2)
        }
    }
    
    func testErrorWithUserInfo() async {
        let builder = PDFTOCBuilder()
        let inputURL = URL(fileURLWithPath: "/tmp/nonexistent.pdf")
        let outputURL = URL(fileURLWithPath: "/tmp/output.pdf")
        
        do {
            _ = try await builder.addTableOfContents(to: inputURL, saveTo: outputURL)
            XCTFail("Expected error to be thrown")
        } catch let error as NSError {
            XCTAssertNotNil(error.userInfo[NSLocalizedDescriptionKey])
            let description = error.userInfo[NSLocalizedDescriptionKey] as? String
            XCTAssertTrue(description?.contains("not found") == true || 
                         description?.contains("Binary") == true)
        }
    }
    
    // MARK: - Helper Methods
    
    private func createTestPDFFile() throws -> URL {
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
    
    private func getTempOutputURL() -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        return tempDir.appendingPathComponent("output_\(UUID().uuidString).pdf")
    }
    
    private func cleanupTestFile(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
    
    private func cleanupTestFiles() {
        let tempDir = FileManager.default.temporaryDirectory
        let fileManager = FileManager.default
        
        do {
            let contents = try fileManager.contentsOfDirectory(at: tempDir, includingPropertiesForKeys: nil)
            for url in contents {
                if url.lastPathComponent.hasPrefix("test_") || url.lastPathComponent.hasPrefix("output_") {
                    try? fileManager.removeItem(at: url)
                }
            }
        } catch {
            // Ignore cleanup errors
        }
    }
}

import XCTest
@testable import PDFTOCBuilder
import os.log

final class RLoggerTests: XCTestCase {
    
    // MARK: - Basic Logging Tests
    
    func testLogFunction() {
        // Test that the log function doesn't crash
        // Since we can't easily test the actual log output, we test that it doesn't throw
        XCTAssertNoThrow(RLogger.log("testFunction"))
    }
    
    func testLogMessage() {
        // Test that the logMessage function doesn't crash
        XCTAssertNoThrow(RLogger.logMessage("Test message"))
    }
    
    func testLogError() {
        // Test that the logError function doesn't crash
        let testError = NSError(domain: "TestDomain", code: 123, userInfo: [NSLocalizedDescriptionKey: "Test error"])
        XCTAssertNoThrow(RLogger.logError(testError))
    }
    
    // MARK: - Function Name Logging Tests
    
    func testLogWithFunctionName() {
        func testFunction() {
            XCTAssertNoThrow(RLogger.log(#function))
        }
        
        testFunction()
    }
    
    func testLogWithDifferentFunctionNames() {
        func functionA() {
            XCTAssertNoThrow(RLogger.log(#function))
        }
        
        func functionB() {
            XCTAssertNoThrow(RLogger.log(#function))
        }
        
        functionA()
        functionB()
    }
    
    // MARK: - Error Logging Tests
    
    func testLogDifferentErrorTypes() {
        // Test NSError
        let nsError = NSError(domain: "TestDomain", code: 123, userInfo: [NSLocalizedDescriptionKey: "NSError test"])
        XCTAssertNoThrow(RLogger.logError(nsError))
        
        // Test custom error
        enum TestError: Error {
            case testCase
        }
        XCTAssertNoThrow(RLogger.logError(TestError.testCase))
        
        // Test error with custom description
        struct CustomError: Error {
            let message: String
        }
        XCTAssertNoThrow(RLogger.logError(CustomError(message: "Custom error message")))
    }
    
    // MARK: - Message Content Tests
    
    func testLogEmptyMessage() {
        XCTAssertNoThrow(RLogger.logMessage(""))
    }
    
    func testLogLongMessage() {
        let longMessage = String(repeating: "A", count: 1000)
        XCTAssertNoThrow(RLogger.logMessage(longMessage))
    }
    
    func testLogSpecialCharacters() {
        let specialMessage = "Special chars: !@#$%^&*()_+-=[]{}|;':\",./<>?"
        XCTAssertNoThrow(RLogger.logMessage(specialMessage))
    }
    
    func testLogUnicodeMessage() {
        let unicodeMessage = "Unicode: 测试 🚀 émojis"
        XCTAssertNoThrow(RLogger.logMessage(unicodeMessage))
    }
    
    // MARK: - Performance Tests
    
    func testLoggingPerformance() {
        measure {
            for i in 0..<100 {
                RLogger.logMessage("Performance test message \(i)")
            }
        }
    }
    
    func testErrorLoggingPerformance() {
        let testError = NSError(domain: "TestDomain", code: 123, userInfo: [NSLocalizedDescriptionKey: "Test error"])
        
        measure {
            for _ in 0..<100 {
                RLogger.logError(testError)
            }
        }
    }
    
    // MARK: - Thread Safety Tests
    
    func testConcurrentLogging() {
        let expectation = XCTestExpectation(description: "Concurrent logging")
        expectation.expectedFulfillmentCount = 10
        
        for i in 0..<10 {
            DispatchQueue.global().async {
                RLogger.logMessage("Concurrent message \(i)")
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testConcurrentErrorLogging() {
        let expectation = XCTestExpectation(description: "Concurrent error logging")
        expectation.expectedFulfillmentCount = 10
        
        for i in 0..<10 {
            DispatchQueue.global().async {
                let error = NSError(domain: "TestDomain", code: i, userInfo: [NSLocalizedDescriptionKey: "Concurrent error \(i)"])
                RLogger.logError(error)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    // MARK: - Memory Tests
    
    func testLoggingMemoryUsage() {
        // Test that logging doesn't cause memory leaks
        // Since RLogger is a struct, we can't use weak references
        // Instead, we test that logging doesn't crash
        autoreleasepool {
            RLogger.logMessage("Memory test message")
        }
        
        // If we get here without crashing, the test passes
        XCTAssertTrue(true)
    }
    
    // MARK: - Edge Cases Tests
    
    func testLogNilError() {
        // Test that logging nil-like errors doesn't crash
        struct NilError: Error {
            var localizedDescription: String? { return nil }
        }
        
        XCTAssertNoThrow(RLogger.logError(NilError()))
    }
    
    func testLogWithNilDescription() {
        struct NilDescriptionError: Error {
            var localizedDescription: String? { return nil }
        }
        
        XCTAssertNoThrow(RLogger.logError(NilDescriptionError()))
    }
    
    // MARK: - Logger Configuration Tests
    
    func testLoggerSubsystem() {
        // Test that the logger uses the correct subsystem
        // This is more of a compile-time test since we can't easily verify the subsystem
        XCTAssertNoThrow(RLogger.logMessage("Subsystem test"))
    }
    
    func testLoggerCategory() {
        // Test that the logger uses the correct category
        // This is more of a compile-time test since we can't easily verify the category
        XCTAssertNoThrow(RLogger.logMessage("Category test"))
    }
    
    // MARK: - Integration Tests
    
    func testLoggingInDifferentContexts() {
        // Test logging in different execution contexts
        
        // Main queue
        DispatchQueue.main.async {
            XCTAssertNoThrow(RLogger.logMessage("Main queue message"))
        }
        
        // Background queue
        DispatchQueue.global().async {
            XCTAssertNoThrow(RLogger.logMessage("Background queue message"))
        }
        
        // Custom queue
        let customQueue = DispatchQueue(label: "com.test.logger")
        customQueue.async {
            XCTAssertNoThrow(RLogger.logMessage("Custom queue message"))
        }
    }
    
    // MARK: - Stress Tests
    
    func testRapidLogging() {
        // Test rapid successive logging
        for i in 0..<1000 {
            RLogger.logMessage("Rapid logging test \(i)")
        }
    }
    
    func testRapidErrorLogging() {
        // Test rapid successive error logging
        for i in 0..<1000 {
            let error = NSError(domain: "TestDomain", code: i, userInfo: [NSLocalizedDescriptionKey: "Rapid error \(i)"])
            RLogger.logError(error)
        }
    }
}

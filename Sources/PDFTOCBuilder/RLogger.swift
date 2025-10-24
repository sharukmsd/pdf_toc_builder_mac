import Foundation
import os.log

/// A simple logger utility for the PDF TOC Builder
public struct RLogger {
    
    /// Logs a message with the current function name
    /// - Parameter function: The function name to log (use #function)
    public static func log(_ function: String) {
        let logger = Logger(subsystem: "com.pdfTOCBuilder", category: "PDFTOCBuilder")
        logger.info("\(function)")
    }
    
    /// Logs a custom message
    /// - Parameter message: The message to log
    public static func logMessage(_ message: String) {
        let logger = Logger(subsystem: "com.pdfTOCBuilder", category: "PDFTOCBuilder")
        logger.info("\(message)")
    }
    
    /// Logs an error message
    /// - Parameter error: The error to log
    public static func logError(_ error: Error) {
        let logger = Logger(subsystem: "com.pdfTOCBuilder", category: "PDFTOCBuilder")
        logger.error("Error: \(error.localizedDescription)")
    }
}

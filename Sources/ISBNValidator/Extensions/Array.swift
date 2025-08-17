//
//  Array.swift
//  ISBNValidator
//
//  Created by David Sherlock on 17/08/2025.
//

import Foundation

public extension Array where Element == String {
    
    /// Filter array to only valid ISBNs.
    ///
    /// ## Example
    /// ```swift
    /// let codes = ["978-0-596-52068-7", "invalid", "0-596-52068-9"]
    /// let valid = codes.validISBNs
    /// // Result: ["978-0-596-52068-7", "0-596-52068-9"]
    /// ```
    var validISBNs: [String] {
        return filter { $0.isISBN }
    }
    
    /// Filter array to only valid ISBN-10s.
    ///
    /// ## Example
    /// ```swift
    /// let codes = ["978-0-596-52068-7", "0-596-52068-9", "159327257X"]
    /// let isbn10s = codes.validISBN10s
    /// // Result: ["0-596-52068-9", "159327257X"]
    /// ```
    var validISBN10s: [String] {
        return filter { $0.isISBN10 }
    }
    
    /// Filter array to only valid ISBN-13s.
    ///
    /// ## Example
    /// ```swift
    /// let codes = ["978-0-596-52068-7", "0-596-52068-9", "979-1-234-56789-0"]
    /// let isbn13s = codes.validISBN13s
    /// // Result: ["978-0-596-52068-7", "979-1-234-56789-0"]
    /// ```
    var validISBN13s: [String] {
        return filter { $0.isISBN13 }
    }
    
    /// Get normalized versions of all valid ISBNs.
    ///
    /// Invalid ISBNs are filtered out automatically.
    ///
    /// ## Example
    /// ```swift
    /// let codes = ["978-0-596-52068-7", "invalid", "0-596-52068-9"]
    /// let normalized = codes.normalizedISBNs
    /// // Result: ["9780596520687", "0596520689"]
    /// ```
    var normalizedISBNs: [String] {
        return compactMap { $0.normalizedISBN }
    }
    
    /// Convert all valid ISBN-10s to ISBN-13 format.
    ///
    /// Leaves ISBN-13s unchanged, filters out invalid ISBNs.
    ///
    /// ## Example
    /// ```swift
    /// let codes = ["0-596-52068-9", "978-0-596-52068-7", "invalid"]
    /// let allAsISBN13 = codes.allAsISBN13
    /// // Result: ["9780596520687", "9780596520687"]
    /// ```
    var allAsISBN13: [String] {
        return compactMap { isbn in
            if isbn.isISBN13 {
                return isbn.normalizedISBN
            } else if isbn.isISBN10 {
                return isbn.toISBN13
            }
            return nil
        }
    }
    
    /// Check if the collection contains any valid ISBNs.
    ///
    /// ## Example
    /// ```swift
    /// let codes = ["978-0-596-52068-7", "invalid", "not-isbn"]
    /// if codes.hasValidISBNs {
    ///     print("Found valid ISBNs")
    /// }
    /// ```
    var hasValidISBNs: Bool {
        return contains { $0.isISBN }
    }
    
}

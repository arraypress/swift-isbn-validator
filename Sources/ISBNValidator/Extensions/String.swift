//
//  String.swift
//  ISBNValidator
//
//  Created by David Sherlock on 17/08/2025.
//

import Foundation

public extension String {
    
    /// Check if this string is a valid ISBN (either ISBN-10 or ISBN-13).
    ///
    /// Validates ISBNs according to the official ISBN standard with proper
    /// checksum validation using modulo 11 for ISBN-10 and modulo 10 for ISBN-13.
    ///
    /// ## Example
    /// ```swift
    /// "978-0-596-52068-7".isISBN  // true (ISBN-13)
    /// "0-596-52068-9".isISBN      // true (ISBN-10)
    /// "1234567890".isISBN         // false (invalid checksum)
    /// ```
    var isISBN: Bool {
        return isISBN10 || isISBN13
    }
    
    /// Check if this string is a valid ISBN-10.
    ///
    /// ISBN-10 uses modulo 11 checksum validation. The last digit can be
    /// 0-9 or X (representing 10).
    ///
    /// ## Example
    /// ```swift
    /// "0-596-52068-9".isISBN10    // true
    /// "159327257X".isISBN10       // true (X checksum)
    /// "978-0-596-52068-7".isISBN10 // false (this is ISBN-13)
    /// ```
    var isISBN10: Bool {
        return ISBNValidator.isValidISBN10(self)
    }
    
    /// Check if this string is a valid ISBN-13.
    ///
    /// ISBN-13 uses modulo 10 checksum validation and must start with
    /// 978 or 979 (EAN prefixes for books).
    ///
    /// ## Example
    /// ```swift
    /// "978-0-596-52068-7".isISBN13  // true
    /// "9780596520687".isISBN13      // true (without hyphens)
    /// "0-596-52068-9".isISBN13      // false (this is ISBN-10)
    /// ```
    var isISBN13: Bool {
        return ISBNValidator.isValidISBN13(self)
    }
    
    /// Get the normalized ISBN without hyphens, spaces, or other separators.
    ///
    /// Returns nil if the ISBN is invalid. Preserves 'X' checksum for ISBN-10.
    ///
    /// ## Example
    /// ```swift
    /// "978-0-596-52068-7".normalizedISBN  // "9780596520687"
    /// "0-596-52068-9".normalizedISBN      // "0596520689"
    /// "invalid".normalizedISBN            // nil
    /// ```
    var normalizedISBN: String? {
        guard isISBN else { return nil }
        return ISBNValidator.normalize(self)
    }
    
    /// Get the ISBN type (10 or 13) if valid, nil otherwise.
    ///
    /// ## Example
    /// ```swift
    /// "0-596-52068-9".isbnType      // 10
    /// "978-0-596-52068-7".isbnType  // 13
    /// "invalid".isbnType             // nil
    /// ```
    var isbnType: Int? {
        if isISBN10 { return 10 }
        if isISBN13 { return 13 }
        return nil
    }
    
    /// Convert ISBN-10 to ISBN-13 format.
    ///
    /// Adds the 978 prefix and recalculates the check digit.
    /// Returns nil if the string is not a valid ISBN-10.
    ///
    /// ## Example
    /// ```swift
    /// "0596520689".toISBN13()  // "9780596520687"
    /// "159327257X".toISBN13()  // "9781593272579"
    /// ```
    var toISBN13: String? {
        guard isISBN10 else { return nil }
        return ISBNValidator.convertToISBN13(self)
    }
    
    /// Convert ISBN-13 to ISBN-10 format (if possible).
    ///
    /// Only ISBN-13s starting with 978 can be converted to ISBN-10.
    /// Returns nil if conversion is not possible or ISBN is invalid.
    ///
    /// ## Example
    /// ```swift
    /// "9780596520687".toISBN10()  // "0596520689"
    /// "9791234567890".toISBN10()  // nil (979 prefix can't convert)
    /// ```
    var toISBN10: String? {
        guard isISBN13 else { return nil }
        return ISBNValidator.convertToISBN10(self)
    }
    
    /// Calculate the check digit for this ISBN.
    ///
    /// Returns the calculated check digit as a string (can be "X" for ISBN-10).
    /// Returns nil if the base ISBN is invalid.
    ///
    /// ## Example
    /// ```swift
    /// "059652068".isbnCheckDigit   // "9" (ISBN-10)
    /// "978059652068".isbnCheckDigit // "7" (ISBN-13)
    /// ```
    var isbnCheckDigit: String? {
        let normalized = ISBNValidator.normalize(self)
        
        if normalized.count == 9 || (normalized.count == 10 && !normalized.hasSuffix("X") && normalized.dropLast().allSatisfy { $0.isNumber }) {
            // ISBN-10 calculation
            return ISBNValidator.calculateISBN10CheckDigit(String(normalized.prefix(9)))
        } else if normalized.count == 12 || normalized.count == 13 {
            // ISBN-13 calculation
            return ISBNValidator.calculateISBN13CheckDigit(String(normalized.prefix(12)))
        }
        
        return nil
    }
    
    /// Check if this ISBN has a valid checksum.
    ///
    /// Validates the check digit according to ISBN-10 or ISBN-13 rules.
    ///
    /// ## Example
    /// ```swift
    /// "0596520689".hasValidISBNChecksum      // true
    /// "0596520688".hasValidISBNChecksum      // false
    /// "9780596520687".hasValidISBNChecksum   // true
    /// ```
    var hasValidISBNChecksum: Bool {
        return isISBN10 || isISBN13
    }
    
    /// Format the ISBN with standard hyphenation.
    ///
    /// Returns a formatted ISBN with hyphens in standard positions.
    /// Note: Full proper hyphenation requires publisher range data.
    /// This provides basic formatting.
    ///
    /// ## Example
    /// ```swift
    /// "9780596520687".formattedISBN  // "978-0-596-52068-7"
    /// "0596520689".formattedISBN     // "0-596-52068-9"
    /// ```
    var formattedISBN: String? {
        guard let normalized = normalizedISBN else { return nil }
        
        if normalized.count == 13 {
            // Basic ISBN-13 formatting: 978-0-596-52068-7
            let prefix = String(normalized.prefix(3))
            let group = String(normalized.dropFirst(3).prefix(1))
            let publisher = String(normalized.dropFirst(4).prefix(3))
            let title = String(normalized.dropFirst(7).prefix(5))
            let check = String(normalized.suffix(1))
            return "\(prefix)-\(group)-\(publisher)-\(title)-\(check)"
        } else if normalized.count == 10 {
            // Basic ISBN-10 formatting: 0-596-52068-9
            let group = String(normalized.prefix(1))
            let publisher = String(normalized.dropFirst(1).prefix(3))
            let title = String(normalized.dropFirst(4).prefix(5))
            let check = String(normalized.suffix(1))
            return "\(group)-\(publisher)-\(title)-\(check)"
        }
        
        return nil
    }
    
}

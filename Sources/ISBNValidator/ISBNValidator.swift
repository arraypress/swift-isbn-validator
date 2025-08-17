//
//  ISBNValidator.swift
//  ISBNValidator
//
//  Comprehensive ISBN-10 and ISBN-13 validation with checksum verification
//  Created on 26/01/2025.
//

import Foundation

/// Internal ISBN validator with checksum algorithms.
///
/// This struct provides the core validation logic for ISBN-10 and ISBN-13 formats,
/// including checksum calculation, format conversion, and normalization.
internal struct ISBNValidator {
    
    /// Normalize an ISBN by removing all non-digit characters except 'X'.
    ///
    /// This method strips out all separators (hyphens, spaces, dots) and preserves
    /// the 'X' character only when it appears as the last character (valid check digit
    /// position for ISBN-10).
    ///
    /// - Parameter isbn: The ISBN string to normalize
    /// - Returns: A normalized ISBN containing only digits and possibly 'X' at the end
    ///
    /// ## Example
    /// ```
    /// normalize("978-0-596-52068-7") // Returns: "9780596520687"
    /// normalize("1-59327-257-X")     // Returns: "159327257X"
    /// normalize("ISBN: 0-596-52068-9") // Returns: "0596520689"
    /// ```
    static func normalize(_ isbn: String) -> String {
        let uppercased = isbn.uppercased()
        var result = ""
        var lastChar: Character? = nil
        
        // Collect all digits and track the last character
        for char in uppercased {
            if char.isNumber {
                result.append(char)
            } else if char == "X" {
                lastChar = char
            }
        }
        
        // Only append X if it was the last non-separator character in the original string
        if lastChar == "X" && uppercased.trimmingCharacters(in: .whitespacesAndNewlines).last == "X" {
            result.append("X")
        }
        
        return result
    }
    
    /// Validate ISBN-10 using modulo 11 checksum algorithm.
    ///
    /// ISBN-10 validation follows these rules:
    /// - Must be exactly 10 characters after normalization
    /// - First 9 characters must be digits
    /// - 10th character can be a digit or 'X' (representing 10)
    /// - Checksum: sum of (digit × weight) must be divisible by 11
    /// - Weights are 10, 9, 8, 7, 6, 5, 4, 3, 2, 1
    ///
    /// - Parameter isbn: The ISBN-10 string to validate
    /// - Returns: `true` if the ISBN-10 is valid, `false` otherwise
    ///
    /// ## Algorithm
    /// ```
    /// sum = 10×d₁ + 9×d₂ + 8×d₃ + ... + 2×d₉ + 1×d₁₀
    /// valid = (sum mod 11) == 0
    /// ```
    static func isValidISBN10(_ isbn: String) -> Bool {
        // First check if the string contains only valid ISBN characters
        // Allow digits, X (for check digit), and common separators
        let uppercased = isbn.uppercased()
        
        // If there are any letters other than X, it's not valid
        for char in uppercased {
            if char.isLetter && char != "X" {
                return false
            }
        }
        
        let normalized = normalize(isbn)
        
        // ISBN-10 must be exactly 10 characters
        guard normalized.count == 10 else { return false }
        
        // First 9 must be digits
        let firstNine = normalized.prefix(9)
        guard firstNine.allSatisfy({ $0.isNumber }) else { return false }
        
        // Calculate checksum
        var sum = 0
        for (index, char) in normalized.enumerated() {
            let weight = 10 - index
            
            if index == 9 && char == "X" {
                sum += 10 * weight
            } else if let digit = char.wholeNumberValue {
                sum += digit * weight
            } else {
                return false
            }
        }
        
        return sum % 11 == 0
    }
    
    /// Validate ISBN-13 using modulo 10 checksum algorithm.
    ///
    /// ISBN-13 validation follows these rules:
    /// - Must be exactly 13 digits (no letters allowed)
    /// - Must start with 978 or 979 (EAN prefixes for books)
    /// - Checksum: alternating weights of 1 and 3
    /// - Sum must be divisible by 10
    ///
    /// - Parameter isbn: The ISBN-13 string to validate
    /// - Returns: `true` if the ISBN-13 is valid, `false` otherwise
    ///
    /// ## Algorithm
    /// ```
    /// sum = 1×d₁ + 3×d₂ + 1×d₃ + 3×d₄ + ... + 1×d₁₃
    /// valid = (sum mod 10) == 0
    /// ```
    static func isValidISBN13(_ isbn: String) -> Bool {
        // First check if the string contains only valid ISBN characters
        // ISBN-13 should not contain any letters
        for char in isbn {
            if char.isLetter {
                return false
            }
        }
        
        let normalized = normalize(isbn)
        
        // ISBN-13 must be exactly 13 digits
        guard normalized.count == 13 else { return false }
        guard normalized.allSatisfy({ $0.isNumber }) else { return false }
        
        // Must start with 978 or 979 (EAN prefixes for books)
        guard normalized.hasPrefix("978") || normalized.hasPrefix("979") else { return false }
        
        // Calculate checksum
        var sum = 0
        for (index, char) in normalized.enumerated() {
            guard let digit = char.wholeNumberValue else { return false }
            sum += digit * (index % 2 == 0 ? 1 : 3)
        }
        
        return sum % 10 == 0
    }
    
    /// Calculate the check digit for an ISBN-10.
    ///
    /// Calculates the 10th digit (check digit) for a 9-digit ISBN-10 base.
    /// The check digit can be 0-9 or X (representing 10).
    ///
    /// - Parameter isbn: A 9-digit ISBN-10 base (without check digit)
    /// - Returns: The calculated check digit as a string ("0"-"9" or "X"), or `nil` if input is invalid
    ///
    /// ## Example
    /// ```
    /// calculateISBN10CheckDigit("059652068") // Returns: "9"
    /// calculateISBN10CheckDigit("159327257") // Returns: "X"
    /// ```
    static func calculateISBN10CheckDigit(_ isbn: String) -> String? {
        let normalized = normalize(isbn)
        
        // Need exactly 9 digits
        guard normalized.count == 9 else { return nil }
        guard normalized.allSatisfy({ $0.isNumber }) else { return nil }
        
        var sum = 0
        for (index, char) in normalized.enumerated() {
            guard let digit = char.wholeNumberValue else { return nil }
            sum += digit * (10 - index)
        }
        
        let checkDigit = (11 - (sum % 11)) % 11
        return checkDigit == 10 ? "X" : String(checkDigit)
    }
    
    /// Calculate the check digit for an ISBN-13.
    ///
    /// Calculates the 13th digit (check digit) for a 12-digit ISBN-13 base.
    /// The check digit is always a single digit (0-9).
    ///
    /// - Parameter isbn: A 12-digit ISBN-13 base (without check digit)
    /// - Returns: The calculated check digit as a string ("0"-"9"), or `nil` if input is invalid
    ///
    /// ## Example
    /// ```
    /// calculateISBN13CheckDigit("978059652068") // Returns: "7"
    /// calculateISBN13CheckDigit("979123456789") // Returns: "6"
    /// ```
    static func calculateISBN13CheckDigit(_ isbn: String) -> String? {
        let normalized = normalize(isbn)
        
        // Need exactly 12 digits
        guard normalized.count == 12 else { return nil }
        guard normalized.allSatisfy({ $0.isNumber }) else { return nil }
        
        var sum = 0
        for (index, char) in normalized.enumerated() {
            guard let digit = char.wholeNumberValue else { return nil }
            sum += digit * (index % 2 == 0 ? 1 : 3)
        }
        
        let checkDigit = (10 - (sum % 10)) % 10
        return String(checkDigit)
    }
    
    /// Convert an ISBN-10 to ISBN-13 format.
    ///
    /// Converts a valid ISBN-10 to ISBN-13 by:
    /// 1. Adding the "978" prefix
    /// 2. Removing the ISBN-10 check digit
    /// 3. Calculating a new ISBN-13 check digit
    ///
    /// - Parameter isbn10: A valid ISBN-10 string
    /// - Returns: The equivalent ISBN-13 string, or `nil` if the input is invalid
    ///
    /// ## Example
    /// ```
    /// convertToISBN13("0596520689")   // Returns: "9780596520687"
    /// convertToISBN13("159327257X")   // Returns: "9781593272579"
    /// ```
    static func convertToISBN13(_ isbn10: String) -> String? {
        guard isValidISBN10(isbn10) else { return nil }
        
        let normalized = normalize(isbn10)
        // Remove the ISBN-10 check digit and add 978 prefix
        let base = "978" + normalized.prefix(9)
        
        // Calculate new ISBN-13 check digit
        guard let checkDigit = calculateISBN13CheckDigit(base) else { return nil }
        
        return base + checkDigit
    }
    
    /// Convert an ISBN-13 to ISBN-10 format (978 prefix only).
    ///
    /// Converts a valid ISBN-13 to ISBN-10 by:
    /// 1. Removing the "978" prefix (only 978 can be converted)
    /// 2. Removing the ISBN-13 check digit
    /// 3. Calculating a new ISBN-10 check digit
    ///
    /// - Parameter isbn13: A valid ISBN-13 string
    /// - Returns: The equivalent ISBN-10 string, or `nil` if the input is invalid or has 979 prefix
    ///
    /// ## Note
    /// Only ISBN-13s with the 978 prefix can be converted to ISBN-10.
    /// ISBN-13s with 979 prefix have no ISBN-10 equivalent.
    ///
    /// ## Example
    /// ```
    /// convertToISBN10("9780596520687") // Returns: "0596520689"
    /// convertToISBN10("9781593272579") // Returns: "159327257X"
    /// convertToISBN10("9791234567896") // Returns: nil (979 prefix)
    /// ```
    static func convertToISBN10(_ isbn13: String) -> String? {
        guard isValidISBN13(isbn13) else { return nil }
        
        let normalized = normalize(isbn13)
        
        // Can only convert ISBN-13 with 978 prefix
        guard normalized.hasPrefix("978") else { return nil }
        
        // Remove 978 prefix and check digit
        let base = String(normalized.dropFirst(3).prefix(9))
        
        // Calculate new ISBN-10 check digit
        guard let checkDigit = calculateISBN10CheckDigit(base) else { return nil }
        
        return base + checkDigit
    }
    
}

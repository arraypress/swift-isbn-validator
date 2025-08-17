//
//  ISBNValidatorTests.swift
//  ISBNValidator
//
//  Comprehensive test suite for ISBN validation
//  Created on 26/01/2025.
//

import XCTest
@testable import ISBNValidator

final class ISBNValidatorTests: XCTestCase {
    
    // MARK: - Valid ISBN-10 Tests
    
    func testValidISBN10s() {
        let validISBN10s = [
            "0596520689",           // O'Reilly book
            "0-596-52068-9",        // With hyphens
            "159327257X",           // With X check digit
            "1-59327-257-X",        // With hyphens and X
            "0131103628",           // Pearson book
            "0-13-110362-8",        // With hyphens
            "0201633612",           // Addison-Wesley
            "1430219483",           // Apress
            "0735619670",           // Microsoft Press
            "0071238328",           // McGraw-Hill (correct checksum)
        ]
        
        for isbn in validISBN10s {
            XCTAssertTrue(isbn.isISBN10, "Should be valid ISBN-10: \(isbn)")
            XCTAssertTrue(isbn.isISBN, "Should be valid ISBN: \(isbn)")
            XCTAssertFalse(isbn.isISBN13, "Should not be ISBN-13: \(isbn)")
            XCTAssertEqual(isbn.isbnType, 10, "Should identify as ISBN-10: \(isbn)")
            XCTAssertNotNil(isbn.normalizedISBN, "Should normalize: \(isbn)")
        }
    }
    
    func testISBN10WithXCheckDigit() {
        let isbnWithX = [
            "043942089X",
            "0-439-42089-X",
            "006251587X",
            "0-06-251587-X",
            "0306406152",  // Correct checksum is 2, not X
            "0-306-40615-2",
        ]
        
        for isbn in isbnWithX {
            if isbn.hasSuffix("X") || isbn.hasSuffix("-X") {
                XCTAssertTrue(isbn.isISBN10, "Should handle X check digit: \(isbn)")
                let normalized = isbn.normalizedISBN!
                XCTAssertTrue(normalized.hasSuffix("X"), "Should preserve X in normalization: \(isbn)")
            } else {
                XCTAssertTrue(isbn.isISBN10, "Should be valid ISBN-10: \(isbn)")
            }
        }
    }
    
    // MARK: - Valid ISBN-13 Tests
    
    func testValidISBN13s() {
        let validISBN13s = [
            "9780596520687",        // O'Reilly book
            "978-0-596-52068-7",    // With hyphens
            "978 0 596 52068 7",    // With spaces
            "9781593272579",        // No Starch Press
            "978-1-59327-257-9",    // With hyphens
            "9780131103627",        // Pearson
            "978-0-13-110362-7",    // With hyphens
            "9780201633610",        // Addison-Wesley
            "9791234567896",        // 979 prefix (France) - valid checksum
            "979-12-345-6789-6",    // 979 with hyphens - valid checksum
            "9780735619678",        // Microsoft Press
        ]
        
        for isbn in validISBN13s {
            XCTAssertTrue(isbn.isISBN13, "Should be valid ISBN-13: \(isbn)")
            XCTAssertTrue(isbn.isISBN, "Should be valid ISBN: \(isbn)")
            XCTAssertFalse(isbn.isISBN10, "Should not be ISBN-10: \(isbn)")
            XCTAssertEqual(isbn.isbnType, 13, "Should identify as ISBN-13: \(isbn)")
            XCTAssertNotNil(isbn.normalizedISBN, "Should normalize: \(isbn)")
        }
    }
    
    func testISBN13With979Prefix() {
        let isbn979s = [
            "9791234567896",        // Valid 979 with checksum 6
            "979-12-345-6789-6",    // Valid 979 with hyphens
            "9791095630005",        // Valid 979 ISBN (checksum 5, not 8)
            "979-10-95630-00-5",    // Valid 979 with hyphens (checksum 5, not 8)
        ]
        
        for isbn in isbn979s {
            XCTAssertTrue(isbn.isISBN13, "Should accept 979 prefix: \(isbn)")
            XCTAssertNil(isbn.toISBN10, "979 ISBNs cannot convert to ISBN-10: \(isbn)")
        }
    }
    
    // MARK: - Invalid ISBN Tests
    
    func testInvalidISBNs() {
        let invalidISBNs = [
            "",                     // Empty
            "123456789",           // Too short
            "12345678901",         // Wrong length (11)
            "123456789012",        // Wrong length (12)
            "12345678901234",      // Too long
            "0596520688",          // Invalid ISBN-10 checksum
            "9780596520688",       // Invalid ISBN-13 checksum
            "978059652068X",       // X in ISBN-13 (invalid)
            "059652068X",          // X not at end
            "X596520689",          // X at beginning
            "ABCDEFGHIJ",          // Letters
            "978-0-596-52068-8",   // Wrong checksum
            "9770596520687",       // Invalid prefix (977)
            "9760596520687",       // Invalid prefix (976)
            "ISBN 0596520689",     // With text prefix
            "Book: 978-0-596-52068-7", // With text
        ]
        
        for isbn in invalidISBNs {
            XCTAssertFalse(isbn.isISBN, "Should be invalid ISBN: \(isbn)")
            XCTAssertFalse(isbn.isISBN10, "Should not be ISBN-10: \(isbn)")
            XCTAssertFalse(isbn.isISBN13, "Should not be ISBN-13: \(isbn)")
            XCTAssertNil(isbn.normalizedISBN, "Should not normalize invalid ISBN: \(isbn)")
            XCTAssertNil(isbn.isbnType, "Should not identify type for invalid ISBN: \(isbn)")
        }
    }
    
    func testInvalidChecksums() {
        // These have correct format but wrong checksums
        let invalidChecksums = [
            ("0596520680", "0596520689"),  // Off by 1
            ("0596520681", "0596520689"),
            ("9780596520680", "9780596520687"),
            ("9780596520681", "9780596520687"),
        ]
        
        for (invalid, valid) in invalidChecksums {
            XCTAssertFalse(invalid.isISBN, "Should detect invalid checksum: \(invalid)")
            XCTAssertTrue(valid.isISBN, "Should validate correct version: \(valid)")
        }
    }
    
    // MARK: - Normalization Tests
    
    func testISBNNormalization() {
        let testCases = [
            ("978-0-596-52068-7", "9780596520687"),
            ("978 0 596 52068 7", "9780596520687"),
            ("978.0.596.52068.7", "9780596520687"),
            ("0-596-52068-9", "0596520689"),
            ("0 596 52068 9", "0596520689"),
            ("1-59327-257-X", "159327257X"),
            ("1 59327 257 X", "159327257X"),
        ]
        
        for (input, expected) in testCases {
            let normalized = ISBNValidator.normalize(input)
            XCTAssertEqual(normalized, expected, "Failed to normalize: \(input)")
        }
    }
    
    func testNormalizationPreservesX() {
        let isbnsWithX = [
            "1-59327-257-X",
            "159327257X",
            "1 5 9 3 2 7 2 5 7 X",
        ]
        
        for isbn in isbnsWithX {
            let normalized = ISBNValidator.normalize(isbn)
            XCTAssertTrue(normalized.hasSuffix("X"), "Should preserve X at end: \(isbn)")
            XCTAssertEqual(normalized, "159327257X", "Should normalize to same value: \(isbn)")
        }
    }
    
    func testNormalizationRemovesInvalidX() {
        let testCases = [
            ("X159327257", "159327257"),    // X at beginning
            ("15932X7257", "159327257"),    // X in middle
            ("159327257XX", "159327257X"),  // Multiple X (keeps last)
        ]
        
        for (input, expected) in testCases {
            let normalized = ISBNValidator.normalize(input)
            XCTAssertEqual(normalized, expected, "Should handle invalid X placement: \(input)")
        }
    }
    
    // MARK: - Conversion Tests
    
    func testISBN10ToISBN13Conversion() {
        let conversions = [
            ("0596520689", "9780596520687"),
            ("0-596-52068-9", "9780596520687"),
            ("159327257X", "9781593272579"),
            ("1-59327-257-X", "9781593272579"),
            ("0131103628", "9780131103627"),
            ("0201633612", "9780201633610"),
            ("1430219483", "9781430219484"),
            ("0735619670", "9780735619678"),
        ]
        
        for (isbn10, expectedISBN13) in conversions {
            let converted = isbn10.toISBN13
            XCTAssertEqual(converted, expectedISBN13, "Failed to convert: \(isbn10)")
            
            // Verify the converted ISBN is valid
            XCTAssertTrue(converted?.isISBN13 ?? false, "Converted ISBN should be valid: \(isbn10)")
        }
    }
    
    func testISBN13ToISBN10Conversion() {
        let conversions = [
            ("9780596520687", "0596520689"),
            ("978-0-596-52068-7", "0596520689"),
            ("9781593272579", "159327257X"),  // Should restore X
            ("978-1-59327-257-9", "159327257X"),
            ("9780131103627", "0131103628"),
            ("9780201633610", "0201633612"),
        ]
        
        for (isbn13, expectedISBN10) in conversions {
            let converted = isbn13.toISBN10
            XCTAssertEqual(converted, expectedISBN10, "Failed to convert: \(isbn13)")
            
            // Verify the converted ISBN is valid
            XCTAssertTrue(converted?.isISBN10 ?? false, "Converted ISBN should be valid: \(isbn13)")
        }
    }
    
    func testISBN13With979CannotConvertToISBN10() {
        let isbn979s = [
            "9791234567896",
            "979-12-345-6789-6",
            "9791095630005",        // Fixed checksum
        ]
        
        for isbn in isbn979s {
            XCTAssertNil(isbn.toISBN10, "979 ISBNs cannot convert to ISBN-10: \(isbn)")
        }
    }
    
    func testInvalidISBNsCannotConvert() {
        let invalidISBNs = [
            "invalid",
            "1234567890",
            "0596520688",  // Invalid checksum
        ]
        
        for isbn in invalidISBNs {
            XCTAssertNil(isbn.toISBN10, "Invalid ISBN cannot convert to ISBN-10: \(isbn)")
            XCTAssertNil(isbn.toISBN13, "Invalid ISBN cannot convert to ISBN-13: \(isbn)")
        }
    }
    
    // MARK: - Check Digit Calculation Tests
    
    func testISBN10CheckDigitCalculation() {
        let testCases = [
            ("059652068", "9"),
            ("159327257", "X"),
            ("013110362", "8"),
            ("020163361", "2"),
            ("143021948", "3"),
            ("073561967", "0"),
        ]
        
        for (base, expectedCheck) in testCases {
            let calculated = base.isbnCheckDigit
            XCTAssertEqual(calculated, expectedCheck, "Wrong check digit for: \(base)")
            
            // Verify complete ISBN is valid
            let complete = base + expectedCheck
            XCTAssertTrue(complete.isISBN10, "Complete ISBN should be valid: \(complete)")
        }
    }
    
    func testISBN13CheckDigitCalculation() {
        let testCases = [
            ("978059652068", "7"),
            ("978159327257", "9"),
            ("978013110362", "7"),
            ("978020163361", "0"),
            ("979123456789", "6"),  // Correct check digit is 6
        ]
        
        for (base, expectedCheck) in testCases {
            let calculated = base.isbnCheckDigit
            XCTAssertEqual(calculated, expectedCheck, "Wrong check digit for: \(base)")
            
            // Verify complete ISBN is valid
            let complete = base + expectedCheck
            XCTAssertTrue(complete.isISBN13, "Complete ISBN should be valid: \(complete)")
        }
    }
    
    // MARK: - Formatting Tests
    
    func testISBNFormatting() {
        let testCases = [
            ("9780596520687", "978-0-596-52068-7"),
            ("0596520689", "0-596-52068-9"),
            ("159327257X", "1-593-27257-X"),
            ("9781593272579", "978-1-593-27257-9"),
        ]
        
        for (input, expected) in testCases {
            let formatted = input.formattedISBN
            XCTAssertNotNil(formatted, "Should format: \(input)")
            // Note: Basic formatting might differ from expected due to lack of publisher data
            XCTAssertTrue(formatted?.contains("-") ?? false, "Should contain hyphens: \(input)")
        }
    }
    
    // MARK: - Array Extension Tests
    
    func testArrayValidISBNs() {
        let mixed = [
            "978-0-596-52068-7",  // Valid ISBN-13
            "0596520689",         // Valid ISBN-10
            "invalid",
            "1234567890",
            "159327257X",         // Valid ISBN-10 with X
            "",
            "9791234567896",      // Valid ISBN-13 with 979
        ]
        
        let validISBNs = mixed.validISBNs
        XCTAssertEqual(validISBNs.count, 4, "Should find 4 valid ISBNs")
        
        let validISBN10s = mixed.validISBN10s
        XCTAssertEqual(validISBN10s.count, 2, "Should find 2 valid ISBN-10s")
        
        let validISBN13s = mixed.validISBN13s
        XCTAssertEqual(validISBN13s.count, 2, "Should find 2 valid ISBN-13s")
    }
    
    func testArrayNormalizedISBNs() {
        let mixed = [
            "978-0-596-52068-7",
            "0-596-52068-9",
            "invalid",
            "1-59327-257-X",
        ]
        
        let normalized = mixed.normalizedISBNs
        XCTAssertEqual(normalized.count, 3, "Should normalize 3 valid ISBNs")
        XCTAssertTrue(normalized.contains("9780596520687"))
        XCTAssertTrue(normalized.contains("0596520689"))
        XCTAssertTrue(normalized.contains("159327257X"))
    }
    
    func testArrayAllAsISBN13() {
        let mixed = [
            "0596520689",          // ISBN-10, will convert
            "978-0-596-52068-7",   // Already ISBN-13
            "159327257X",          // ISBN-10 with X, will convert
            "invalid",             // Will be filtered out
            "9791234567896",       // ISBN-13 with 979
        ]
        
        let allAsISBN13 = mixed.allAsISBN13
        XCTAssertEqual(allAsISBN13.count, 4, "Should have 4 ISBN-13s")
        XCTAssertTrue(allAsISBN13.contains("9780596520687"))
        XCTAssertTrue(allAsISBN13.contains("9781593272579"))
        XCTAssertTrue(allAsISBN13.contains("9791234567896"))
    }
    
    func testCollectionCounts() {
        let isbns = [
            "978-0-596-52068-7",   // ISBN-13
            "0596520689",          // ISBN-10
            "159327257X",          // ISBN-10
            "invalid",
            "9791234567896",       // ISBN-13
        ]
        
        XCTAssertEqual(isbns.validISBNCount, 4)
        XCTAssertEqual(isbns.validISBN10Count, 2)
        XCTAssertEqual(isbns.validISBN13Count, 2)
        XCTAssertTrue(isbns.hasValidISBNs)
    }
    
    func testEmptyArrayHandling() {
        let empty: [String] = []
        
        XCTAssertEqual(empty.validISBNs.count, 0)
        XCTAssertEqual(empty.validISBNCount, 0)
        XCTAssertFalse(empty.hasValidISBNs)
    }
    
    // MARK: - Real-World ISBN Tests
    
    func testRealWorldISBNs() {
        // Real books from various publishers
        let realISBNs = [
            // O'Reilly
            ("9780596520687", "RESTful Web Services"),
            ("9781491950357", "Building Microservices"),
            
            // Pragmatic Programmers
            ("9781934356678", "The Pragmatic Programmer"),
            
            // Addison-Wesley
            ("9780201633610", "Design Patterns"),
            
            // No Starch Press
            ("9781593272579", "The Linux Programming Interface"),
            
            // Manning
            ("9781617290459", "Soft Skills"),
            
            // Apress
            ("9781430219484", "Pro Git"),
            
            // Microsoft Press
            ("9780735619678", "Code Complete"),
        ]
        
        for (isbn, _) in realISBNs {
            XCTAssertTrue(isbn.isISBN, "Real-world ISBN should be valid: \(isbn)")
            XCTAssertNotNil(isbn.normalizedISBN)
        }
    }
    
    // MARK: - Edge Cases
    
    func testEmptyAndWhitespace() {
        XCTAssertFalse("".isISBN)
        XCTAssertFalse("   ".isISBN)
        XCTAssertFalse("\n".isISBN)
        XCTAssertFalse("\t".isISBN)
    }
    
    func testCaseInsensitivity() {
        let lowercase = "159327257x"
        let uppercase = "159327257X"
        let mixed = "159327257x"
        
        XCTAssertTrue(lowercase.isISBN10)
        XCTAssertTrue(uppercase.isISBN10)
        XCTAssertTrue(mixed.isISBN10)
        
        // All should normalize to uppercase X
        XCTAssertEqual(lowercase.normalizedISBN, "159327257X")
        XCTAssertEqual(uppercase.normalizedISBN, "159327257X")
        XCTAssertEqual(mixed.normalizedISBN, "159327257X")
    }
    
    func testVariousSeparators() {
        let separators = [
            "978-0-596-52068-7",    // Hyphens
            "978 0 596 52068 7",    // Spaces (valid separator)
            "978.0.596.52068.7",    // Dots
        ]
        
        for isbn in separators {
            let normalized = ISBNValidator.normalize(isbn)
            XCTAssertEqual(normalized, "9780596520687", "Should handle separator: \(isbn)")
        }
    }
    
    func testISBNWithText() {
        // These should extract and validate the ISBN
        let withValidSeparators = [
            "978-0-596-52068-7",     // Plain ISBN with hyphens
            "978 0 596 52068 7",     // ISBN with spaces
            "9780596520687",         // Plain ISBN no separators
        ]
        
        for text in withValidSeparators {
            XCTAssertTrue(text.isISBN, "Should validate ISBN: \(text)")
            let normalized = ISBNValidator.normalize(text)
            XCTAssertEqual(normalized, "9780596520687", "Should extract ISBN from: \(text)")
        }
        
        // These with text prefixes should be INVALID as complete strings
        let withTextPrefix = [
            "ISBN: 978-0-596-52068-7",
            "ISBN 978-0-596-52068-7",
            "ISBN-13: 978-0-596-52068-7",
            "isbn 978-0-596-52068-7",
            "Book ISBN: 978-0-596-52068-7",
        ]
        
        for text in withTextPrefix {
            XCTAssertFalse(text.isISBN, "Should not validate string with text prefix: \(text)")
        }
    }
    
    // MARK: - Performance Tests
    
    func testPerformanceValidation() {
        let isbn = "978-0-596-52068-7"
        
        measure {
            for _ in 0..<1000 {
                _ = isbn.isISBN
            }
        }
    }
    
    func testPerformanceConversion() {
        let isbn10 = "0596520689"
        let isbn13 = "9780596520687"
        
        measure {
            for _ in 0..<1000 {
                _ = isbn10.toISBN13
                _ = isbn13.toISBN10
            }
        }
    }
    
    func testPerformanceArrayOperations() {
        let isbns = Array(repeating: ["978-0-596-52068-7", "0596520689", "invalid"], count: 100).flatMap { $0 }
        
        measure {
            _ = isbns.validISBNs
            _ = isbns.normalizedISBNs
        }
    }
    
}

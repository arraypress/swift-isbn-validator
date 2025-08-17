//
//  Collection.swift
//  ISBNValidator
//
//  Created by David Sherlock on 17/08/2025.
//

import Foundation

public extension Collection where Element == String {
    
    /// Count valid ISBNs in the collection.
    ///
    /// ## Example
    /// ```swift
    /// let codes = ["978-0-596-52068-7", "invalid", "0-596-52068-9"]
    /// let count = codes.validISBNCount
    /// // Result: 2
    /// ```
    var validISBNCount: Int {
        return self.lazy.filter { $0.isISBN }.count
    }
    
    /// Count valid ISBN-10s in the collection.
    var validISBN10Count: Int {
        return self.lazy.filter { $0.isISBN10 }.count
    }
    
    /// Count valid ISBN-13s in the collection.
    var validISBN13Count: Int {
        return self.lazy.filter { $0.isISBN13 }.count
    }
    
}

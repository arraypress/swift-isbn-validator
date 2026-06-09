# Swift ISBN Validator

Comprehensive ISBN-10 and ISBN-13 validation for Swift, with proper checksum verification, normalization, format conversion, and batch helpers — all exposed as ergonomic `String`, `Array`, and `Collection` extensions. Zero dependencies; pure Foundation.

## Features

- 🎯 **ISBN-10 & ISBN-13** — full support with the correct modulo-11 and modulo-10 checksum algorithms
- ✅ **Checksum verification** — `isISBN`, `isISBN10`, `isISBN13`, and `hasValidISBNChecksum`
- 🧮 **Check-digit calculation** — `isbnCheckDigit` computes the trailing digit (including `X` for ISBN-10)
- 🔄 **Format conversion** — `toISBN13` and `toISBN10` (978-prefixed only) between the two standards
- 🧹 **Normalization** — `normalizedISBN` strips hyphens, spaces, and dots while preserving the `X` check digit
- 🏷️ **Type detection** — `isbnType` returns `10`, `13`, or `nil`
- 💅 **Basic hyphenation** — `formattedISBN` adds standard separators for display
- 📚 **Batch processing** — `validISBNs`, `validISBN10s`, `validISBN13s`, `normalizedISBNs`, `allAsISBN13`
- 📊 **Counting helpers** — `validISBNCount`, `validISBN10Count`, `validISBN13Count` over any collection
- 🔡 **Separator-agnostic** — accepts hyphenated, spaced, or prefixed input strings
- 📦 **Zero dependencies** — pure Foundation, lightweight extensions
- 🧪 **Well tested** — checksum, conversion, and normalization edge cases

## Requirements

- iOS 13.0+ / macOS 10.15+ / tvOS 13.0+ / watchOS 6.0+
- Swift 6.1+
- Xcode 16.0+

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/arraypress/swift-isbn-validator.git", from: "1.0.0")
]
```

## Usage

### Validation

```swift
import ISBNValidator

"978-0-596-52068-7".isISBN    // true  (ISBN-13)
"0-596-52068-9".isISBN10      // true
"159327257X".isISBN10         // true  (X check digit)
"9780596520687".isISBN13      // true
"1234567890".isISBN           // false (invalid checksum)
```

### Type detection and normalization

```swift
"0-596-52068-9".isbnType         // 10
"978-0-596-52068-7".isbnType     // 13

"978-0-596-52068-7".normalizedISBN  // "9780596520687"
"invalid".normalizedISBN            // nil
```

### Conversion between formats

```swift
"0596520689".toISBN13   // "9780596520687"
"159327257X".toISBN13   // "9781593272579"

"9780596520687".toISBN10  // "0596520689"
"9791234567890".toISBN10  // nil (979 prefix has no ISBN-10 equivalent)
```

### Check digits and formatting

```swift
"059652068".isbnCheckDigit     // "9"  (ISBN-10)
"978059652068".isbnCheckDigit  // "7"  (ISBN-13)

"9780596520687".formattedISBN  // "978-0-596-52068-7"
"0596520689".formattedISBN     // "0-596-52068-9"
```

### Batch processing

```swift
let codes = ["978-0-596-52068-7", "invalid", "0-596-52068-9", "159327257X"]

codes.validISBNs        // valid entries only
codes.validISBN10s      // ["0-596-52068-9", "159327257X"]
codes.validISBN13s      // ["978-0-596-52068-7"]
codes.normalizedISBNs   // ["9780596520687", "0596520689", "159327257X"]
codes.allAsISBN13       // every valid ISBN as ISBN-13
codes.hasValidISBNs     // true

codes.validISBNCount     // 3
codes.validISBN10Count   // 2
codes.validISBN13Count   // 1
```

## How It Works

ISBN-10 is validated with a weighted modulo-11 checksum (weights 10…1, with `X` representing 10). ISBN-13 uses an alternating 1/3-weight modulo-10 checksum and must carry the `978` or `979` EAN prefix. Conversion adds or removes the `978` prefix and recomputes the appropriate check digit; `979`-prefixed ISBN-13s have no ISBN-10 equivalent and convert to `nil`.

## Testing

```bash
swift test
```

Tests cover checksum validation, format conversion, normalization, and the batch/collection helpers.

## License

MIT License — see LICENSE file for details.

## Author

Created by David Sherlock ([ArrayPress](https://github.com/arraypress)) in 2026.

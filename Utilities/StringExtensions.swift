import Foundation
import UIKit

/// Useful String extensions for validation, formatting, and manipulation

extension String {
    
    // MARK: - Validation
    
    /// Checks if string is a valid email address
    var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
    
    /// Checks if string is a valid phone number (10 digits)
    var isValidPhone: Bool {
        let phoneRegex = "^[0-9]{10}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: self)
    }
    
    /// Checks if string is a valid URL
    var isValidURL: Bool {
        if let url = URL(string: self) {
            return UIApplication.shared.canOpenURL(url)
        }
        return false
    }
    
    /// Checks if string contains only letters
    var isAlphabetic: Bool {
        return !isEmpty && range(of: "[^a-zA-Z]", options: .regularExpression) == nil
    }
    
    /// Checks if string contains only numbers
    var isNumeric: Bool {
        return !isEmpty && range(of: "[^0-9]", options: .regularExpression) == nil
    }
    
    /// Checks if string contains only alphanumeric characters
    var isAlphanumeric: Bool {
        return !isEmpty && range(of: "[^a-zA-Z0-9]", options: .regularExpression) == nil
    }
    
    // MARK: - Formatting
    
    /// Trims whitespace and newlines
    var trimmed: String {
        return trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Capitalizes first letter
    var capitalizedFirst: String {
        guard !isEmpty else { return self }
        return prefix(1).uppercased() + dropFirst()
    }
    
    /// Converts to camelCase
    var camelCased: String {
        let words = components(separatedBy: CharacterSet.alphanumerics.inverted)
        guard let first = words.first else { return self }
        let rest = words.dropFirst().map { $0.capitalizedFirst }
        return ([first.lowercased()] + rest).joined()
    }
    
    /// Converts to snake_case
    var snakeCased: String {
        let pattern = "([a-z0-9])([A-Z])"
        let regex = try? NSRegularExpression(pattern: pattern, options: [])
        let range = NSRange(location: 0, length: count)
        let result = regex?.stringByReplacingMatches(
            in: self,
            options: [],
            range: range,
            withTemplate: "$1_$2"
        )
        return result?.lowercased() ?? self
    }
    
    /// Removes all whitespace
    var withoutSpaces: String {
        return replacingOccurrences(of: " ", with: "")
    }
    
    /// Truncates string to specified length with ellipsis
    func truncated(to length: Int, trailing: String = "...") -> String {
        if count > length {
            return prefix(length) + trailing
        }
        return self
    }
    
    // MARK: - Manipulation
    
    /// Reverses the string
    var reversed: String {
        return String(self.reversed())
    }
    
    /// Counts occurrences of substring
    func count(of substring: String) -> Int {
        return components(separatedBy: substring).count - 1
    }
    
    /// Replaces first occurrence
    func replacingFirstOccurrence(of target: String, with replacement: String) -> String {
        if let range = self.range(of: target) {
            return self.replacingCharacters(in: range, with: replacement)
        }
        return self
    }
    
    /// Removes prefix if present
    func removingPrefix(_ prefix: String) -> String {
        guard hasPrefix(prefix) else { return self }
        return String(dropFirst(prefix.count))
    }
    
    /// Removes suffix if present
    func removingSuffix(_ suffix: String) -> String {
        guard hasSuffix(suffix) else { return self }
        return String(dropLast(suffix.count))
    }
    
    /// Extracts all numbers from string
    var extractNumbers: String {
        return components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
    }
    
    /// Extracts all letters from string
    var extractLetters: String {
        return components(separatedBy: CharacterSet.letters.inverted).joined()
    }
    
    // MARK: - Encoding/Decoding
    
    /// Base64 encoded string
    var base64Encoded: String? {
        return data(using: .utf8)?.base64EncodedString()
    }
    
    /// Base64 decoded string
    var base64Decoded: String? {
        guard let data = Data(base64Encoded: self) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    /// URL encoded string
    var urlEncoded: String? {
        return addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
    }
    
    /// URL decoded string
    var urlDecoded: String? {
        return removingPercentEncoding
    }
    
    // MARK: - Subscripts
    
    /// Access character at index
    subscript(index: Int) -> Character {
        return self[self.index(startIndex, offsetBy: index)]
    }
    
    /// Access substring with range
    subscript(range: Range<Int>) -> String {
        let start = index(startIndex, offsetBy: range.lowerBound)
        let end = index(startIndex, offsetBy: range.upperBound)
        return String(self[start..<end])
    }
    
    // MARK: - Localization
    
    /// Returns localized string
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
    
    /// Returns localized string with arguments
    func localized(with arguments: CVarArg...) -> String {
        return String(format: localized, arguments: arguments)
    }
    
    // MARK: - Conversions
    
    /// Converts to Int if possible
    var toInt: Int? {
        return Int(self)
    }
    
    /// Converts to Double if possible
    var toDouble: Double? {
        return Double(self)
    }
    
    /// Converts to Bool if possible
    var toBool: Bool? {
        switch lowercased() {
        case "true", "yes", "1":
            return true
        case "false", "no", "0":
            return false
        default:
            return nil
        }
    }
    
    /// Converts to Date with given format
    func toDate(format: String = "yyyy-MM-dd") -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.date(from: self)
    }
    
    /// Converts to URL
    var toURL: URL? {
        return URL(string: self)
    }
    
    // MARK: - Utilities
    
    /// Returns number of words
    var wordCount: Int {
        let words = components(separatedBy: .whitespacesAndNewlines)
        return words.filter { !$0.isEmpty }.count
    }
    
    /// Returns number of characters (excluding whitespace)
    var characterCount: Int {
        return filter { !$0.isWhitespace }.count
    }
    
    /// Checks if string contains substring (case insensitive)
    func containsIgnoringCase(_ substring: String) -> Bool {
        return range(of: substring, options: .caseInsensitive) != nil
    }
    
    /// Generates random string of specified length
    static func random(length: Int) -> String {
        let letters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<length).map { _ in letters.randomElement()! })
    }
}

// MARK: - Usage Examples

/*
 
 // Validation
 "test@example.com".isValidEmail    // true
 "1234567890".isValidPhone          // true
 "https://google.com".isValidURL    // true
 "Hello".isAlphabetic               // true
 "12345".isNumeric                  // true
 
 // Formatting
 "  hello world  ".trimmed          // "hello world"
 "hello world".capitalizedFirst     // "Hello world"
 "hello_world".camelCased           // "helloWorld"
 "HelloWorld".snakeCased            // "hello_world"
 
 // Manipulation
 "Hello".reversed                   // "olleH"
 "Hello World".count(of: "o")       // 2
 "Hello World".replacingFirstOccurrence(of: "o", with: "0") // "Hell0 World"
 
 // Truncation
 "This is a long string".truncated(to: 10) // "This is a..."
 
 // Extract
 "abc123def456".extractNumbers      // "123456"
 "abc123def456".extractLetters      // "abcdef"
 
 // Encoding
 "Hello".base64Encoded              // "SGVsbG8="
 "SGVsbG8=".base64Decoded           // "Hello"
 "hello world".urlEncoded           // "hello%20world"
 
 // Subscripts
 let str = "Hello"
 str[0]                             // "H"
 str[0..<3]                         // "Hel"
 
 // Conversions
 "123".toInt                        // 123
 "3.14".toDouble                    // 3.14
 "true".toBool                      // true
 "2026-01-12".toDate()              // Date object
 
 // Utilities
 "Hello World".wordCount            // 2
 "Hello World".characterCount       // 10
 "Hello".containsIgnoringCase("HELLO") // true
 String.random(length: 10)          // Random string
 
 */

import Foundation

#if os(Linux)
import FoundationNetworking
#endif

#if compiler(<6.0)
extension NSLocking {
    @discardableResult
    func withLock<Result>(_ operation: () throws -> Result) rethrows -> Result {
        self.lock()
        defer { self.unlock() }
        return try operation()
    }
}

public extension Sequence {
    func count(where predicate: (Element) throws -> Bool) rethrows -> Int {
        try self.reduce(into: 0) { count, element in
            if try predicate(element) {
                count += 1
            }
        }
    }
}
#endif

enum FoundationFormattingCompatibility {
    static func date(
        _ value: Date,
        template: String,
        locale: Locale = .current) -> String
    {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter.string(from: value)
    }

    static func date(
        _ value: Date,
        dateStyle: DateFormatter.Style,
        timeStyle: DateFormatter.Style,
        locale: Locale = .current) -> String
    {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateStyle = dateStyle
        formatter.timeStyle = timeStyle
        return formatter.string(from: value)
    }

    static func currency(
        _ value: Double,
        code: String,
        maximumFractionDigits: Int? = nil) -> String
    {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        if let maximumFractionDigits {
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = maximumFractionDigits
        }
        return formatter.string(from: NSNumber(value: value)) ?? "\(code) \(value)"
    }

    static func groupedInteger(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    static func decimal(_ value: Double, maximumFractionDigits: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maximumFractionDigits
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }
}

#if os(Linux) && compiler(<6.0)
public extension BinaryInteger {
    func formatted() -> String {
        String(describing: self)
    }
}

public extension BinaryFloatingPoint {
    func formatted() -> String {
        String(describing: self)
    }
}
#endif

// FoundationNetworking only gained URLSession's async convenience methods in
// newer Swift toolchains. CodexBar uses the native methods on macOS; this shim
// keeps the Swift 5.9 Linux validation build behaviorally equivalent.
#if os(Linux) && compiler(<6.0)
public extension URLSession {
    func data(
        for request: URLRequest,
        delegate _: URLSessionTaskDelegate? = nil) async throws -> (Data, URLResponse)
    {
        try await withCheckedThrowingContinuation { continuation in
            let task = self.dataTask(with: request) { data, response, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let data, let response {
                    continuation.resume(returning: (data, response))
                } else {
                    continuation.resume(throwing: URLError(.badServerResponse))
                }
            }
            task.resume()
        }
    }

    func data(
        from url: URL,
        delegate: URLSessionTaskDelegate? = nil) async throws -> (Data, URLResponse)
    {
        try await self.data(for: URLRequest(url: url), delegate: delegate)
    }
}
#endif

import Foundation

/// Flexible date parser supporting various formats
struct DateParser {
    private static let calendar = Calendar.current

    /// Parse a date string with flexible formats
    /// - Parameter string: The date string to parse
    /// - Returns: The parsed date, or nil if parsing fails
    static func parse(_ string: String) -> Date? {
        let trimmed = string.trimmingCharacters(in: .whitespaces).lowercased()

        // Try relative words first
        if let date = parseRelativeWord(trimmed) {
            return date
        }

        // Try relative offset (e.g., +1h, +2d)
        if let date = parseRelativeOffset(trimmed) {
            return date
        }

        // Try combined format (e.g., "tomorrow 10:00")
        if let date = parseCombined(string) {
            return date
        }

        // Try standard date formats
        if let date = parseStandardFormats(string) {
            return date
        }

        return nil
    }

    /// Parse relative words like "today", "tomorrow", "yesterday"
    private static func parseRelativeWord(_ string: String) -> Date? {
        let now = Date()

        switch string {
        case "now":
            return now
        case "today":
            return calendar.startOfDay(for: now)
        case "tomorrow":
            return calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now))
        case "yesterday":
            return calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now))
        default:
            return nil
        }
    }

    /// Parse relative offsets like "+1h", "+2d", "+1w", "+1m"
    private static func parseRelativeOffset(_ string: String) -> Date? {
        guard string.hasPrefix("+") || string.hasPrefix("-") else { return nil }

        let isNegative = string.hasPrefix("-")
        let withoutSign = String(string.dropFirst())

        guard withoutSign.count >= 2 else { return nil }

        let unitChar = withoutSign.last!
        guard let value = Int(withoutSign.dropLast()) else { return nil }

        let adjustedValue = isNegative ? -value : value

        let component: Calendar.Component
        switch unitChar {
        case "h":
            component = .hour
        case "d":
            component = .day
        case "w":
            component = .weekOfYear
        case "m":
            component = .month
        default:
            return nil
        }

        return calendar.date(byAdding: component, value: adjustedValue, to: Date())
    }

    /// Parse combined format like "tomorrow 10:00"
    private static func parseCombined(_ string: String) -> Date? {
        let parts = string.split(separator: " ", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return nil }

        let datePart = parts[0].lowercased()
        let timePart = parts[1]

        // Try to parse the date part as a relative word
        guard let baseDate = parseRelativeWord(datePart) else { return nil }

        // Parse the time part
        let timeComponents = timePart.split(separator: ":").compactMap { Int($0) }
        guard timeComponents.count >= 1 else { return nil }

        let hour = timeComponents[0]
        let minute = timeComponents.count > 1 ? timeComponents[1] : 0

        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: baseDate)
    }

    /// Parse standard date formats
    private static func parseStandardFormats(_ string: String) -> Date? {
        let formatters: [DateFormatter] = [
            // ISO 8601
            createFormatter("yyyy-MM-dd'T'HH:mm:ss"),
            createFormatter("yyyy-MM-dd'T'HH:mm"),
            // Date + time
            createFormatter("yyyy-MM-dd HH:mm:ss"),
            createFormatter("yyyy-MM-dd HH:mm"),
            // Date only
            createFormatter("yyyy-MM-dd"),
            // US formats
            createFormatter("MM/dd/yyyy HH:mm"),
            createFormatter("MM/dd/yyyy"),
        ]

        for formatter in formatters {
            if let date = formatter.date(from: string) {
                return date
            }
        }

        // Try ISO8601DateFormatter for full ISO format
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = isoFormatter.date(from: string) {
            return date
        }

        isoFormatter.formatOptions = [.withInternetDateTime]
        if let date = isoFormatter.date(from: string) {
            return date
        }

        return nil
    }

    private static func createFormatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }
}

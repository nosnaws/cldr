import EventKit
import Foundation

/// Codable event model for JSON output
struct CalendarEvent: Codable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let isAllDay: Bool
    let calendar: String
    let location: String?
    let notes: String?

    init(from event: EKEvent) {
        self.id = event.eventIdentifier ?? ""
        self.title = event.title ?? ""
        self.startDate = event.startDate
        self.endDate = event.endDate
        self.isAllDay = event.isAllDay
        self.calendar = event.calendar?.title ?? ""
        self.location = event.location
        self.notes = event.notes
    }
}

/// Codable calendar model for JSON output
struct CalendarInfo: Codable {
    let id: String
    let title: String
    let type: String
    let color: String
    let isImmutable: Bool

    init(from calendar: EKCalendar) {
        self.id = calendar.calendarIdentifier
        self.title = calendar.title
        self.type = Self.typeName(for: calendar.type)
        self.color = calendar.cgColor?.hexString ?? ""
        self.isImmutable = calendar.isImmutable
    }

    private static func typeName(for type: EKCalendarType) -> String {
        switch type {
        case .local: return "local"
        case .calDAV: return "calDAV"
        case .exchange: return "exchange"
        case .subscription: return "subscription"
        case .birthday: return "birthday"
        @unknown default: return "unknown"
        }
    }
}

extension CGColor {
    var hexString: String {
        guard let components = components, components.count >= 3 else {
            return ""
        }
        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}

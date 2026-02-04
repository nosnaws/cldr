import EventKit
import Foundation

/// Wrapper around EKEventStore for calendar operations
final class CalendarManager {
    static let shared = CalendarManager()

    private let eventStore = EKEventStore()

    private init() {}

    /// Request calendar access
    func requestAccess() async throws -> Bool {
        if #available(macOS 14.0, *) {
            return try await eventStore.requestFullAccessToEvents()
        } else {
            return try await eventStore.requestAccess(to: .event)
        }
    }

    /// Check current authorization status
    var authorizationStatus: EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }

    /// Ensure we have calendar access, requesting if needed
    func ensureAccess() async throws {
        switch authorizationStatus {
        case .authorized, .fullAccess:
            return
        case .notDetermined:
            let granted = try await requestAccess()
            if !granted {
                throw CalendarError.accessDenied
            }
        case .denied:
            throw CalendarError.accessDenied
        case .restricted:
            throw CalendarError.accessRestricted
        case .writeOnly:
            throw CalendarError.writeOnlyAccess
        @unknown default:
            throw CalendarError.unknownAuthorizationStatus
        }
    }

    /// Get all available calendars
    func getCalendars() -> [EKCalendar] {
        eventStore.calendars(for: .event)
    }

    /// Find a calendar by name (case-insensitive)
    func findCalendar(named name: String) -> EKCalendar? {
        getCalendars().first { $0.title.lowercased() == name.lowercased() }
    }

    /// Fetch events in a date range for a specific calendar
    func fetchEvents(from startDate: Date, to endDate: Date, calendar: EKCalendar) -> [EKEvent] {
        let predicate = eventStore.predicateForEvents(
            withStart: startDate,
            end: endDate,
            calendars: [calendar]
        )
        return eventStore.events(matching: predicate).sorted { $0.startDate < $1.startDate }
    }

    /// Create a new event
    func createEvent(
        title: String,
        start: Date,
        end: Date,
        calendarName: String,
        allDay: Bool = false,
        location: String? = nil,
        notes: String? = nil
    ) throws -> EKEvent {
        guard let calendar = findCalendar(named: calendarName) else {
            throw CalendarError.calendarNotFound(calendarName)
        }

        let event = EKEvent(eventStore: eventStore)
        event.title = title
        event.startDate = start
        event.endDate = end
        event.isAllDay = allDay
        event.calendar = calendar
        event.location = location
        event.notes = notes

        try eventStore.save(event, span: .thisEvent)
        return event
    }

    /// Find an event by its identifier
    func findEvent(byId id: String) -> EKEvent? {
        eventStore.event(withIdentifier: id)
    }

    /// Delete an event
    func deleteEvent(_ event: EKEvent) throws {
        try eventStore.remove(event, span: .thisEvent)
    }

    /// Delete an event by its identifier
    func deleteEvent(byId id: String) throws {
        guard let event = findEvent(byId: id) else {
            throw CalendarError.eventNotFound(id)
        }
        try deleteEvent(event)
    }
}

enum CalendarError: LocalizedError {
    case accessDenied
    case accessRestricted
    case writeOnlyAccess
    case unknownAuthorizationStatus
    case calendarNotFound(String)
    case eventNotFound(String)
    case invalidDateRange

    var errorDescription: String? {
        switch self {
        case .accessDenied:
            return "Calendar access denied. Please grant calendar access in System Settings > Privacy & Security > Calendars."
        case .accessRestricted:
            return "Calendar access is restricted on this device."
        case .writeOnlyAccess:
            return "Only write access to calendars is available. Full access is required."
        case .unknownAuthorizationStatus:
            return "Unknown calendar authorization status."
        case .calendarNotFound(let name):
            return "Calendar '\(name)' not found. Use 'cldr calendars' to list available calendars."
        case .eventNotFound(let id):
            return "Event with ID '\(id)' not found."
        case .invalidDateRange:
            return "Invalid date range: start date must be before end date."
        }
    }
}

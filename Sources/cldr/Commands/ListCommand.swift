import ArgumentParser
import EventKit
import Foundation

struct ListCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "list",
        abstract: "List events from a calendar"
    )

    @Option(name: .long, help: "Calendar name (required)")
    var calendar: String

    @Option(name: .long, help: "Start date (e.g., 2024-01-01, tomorrow, +1h)")
    var start: String?

    @Option(name: .long, help: "End date (e.g., 2024-01-31, +1w)")
    var end: String?

    @Flag(name: .long, help: "Events in the next hour")
    var nextHour: Bool = false

    @Flag(name: .long, help: "Events for today")
    var today: Bool = false

    @Flag(name: .long, help: "Events for the next 7 days")
    var nextWeek: Bool = false

    @Flag(name: .long, help: "Events for the next 30 days")
    var nextMonth: Bool = false

    @Flag(name: .long, help: "Output as JSON")
    var json: Bool = false

    func validate() throws {
        // Ensure at least one date filter is provided
        let hasFilter = start != nil || nextHour || today || nextWeek || nextMonth
        if !hasFilter {
            throw ValidationError("You must specify a date filter: --start/--end, --next-hour, --today, --next-week, or --next-month")
        }
    }

    func run() async throws {
        let manager = CalendarManager.shared
        try await manager.ensureAccess()

        guard let ekCalendar = manager.findCalendar(named: calendar) else {
            throw CalendarError.calendarNotFound(calendar)
        }

        let (startDate, endDate) = try resolveDateRange()

        let events = manager.fetchEvents(from: startDate, to: endDate, calendar: ekCalendar)

        if json {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            let calendarEvents = events.map { CalendarEvent(from: $0) }
            let data = try encoder.encode(calendarEvents)
            print(String(data: data, encoding: .utf8)!)
        } else {
            if events.isEmpty {
                print("No events found.")
            } else {
                print("Events in '\(calendar)':\n")
                for event in events {
                    printEvent(event)
                }
            }
        }
    }

    private func resolveDateRange() throws -> (Date, Date) {
        let cal = Calendar.current
        let now = Date()

        if nextHour {
            return (now, cal.date(byAdding: .hour, value: 1, to: now)!)
        }

        if today {
            let startOfDay = cal.startOfDay(for: now)
            let endOfDay = cal.date(byAdding: .day, value: 1, to: startOfDay)!
            return (startOfDay, endOfDay)
        }

        if nextWeek {
            return (now, cal.date(byAdding: .day, value: 7, to: now)!)
        }

        if nextMonth {
            return (now, cal.date(byAdding: .day, value: 30, to: now)!)
        }

        // Custom start/end
        guard let startStr = start else {
            throw ValidationError("Start date is required when not using preset filters")
        }

        guard let startDate = DateParser.parse(startStr) else {
            throw ValidationError("Invalid start date format: \(startStr)")
        }

        let endDate: Date
        if let endStr = end {
            guard let parsed = DateParser.parse(endStr) else {
                throw ValidationError("Invalid end date format: \(endStr)")
            }
            endDate = parsed
        } else {
            // Default to end of start day
            endDate = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: startDate))!
        }

        if startDate >= endDate {
            throw CalendarError.invalidDateRange
        }

        return (startDate, endDate)
    }

    private func printEvent(_ event: EKEvent) {
        let dateFormatter = DateFormatter()

        if event.isAllDay {
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let dateStr = dateFormatter.string(from: event.startDate)
            print("  [\(dateStr)] \(event.title ?? "(No title)") (all-day)")
        } else {
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
            let startStr = dateFormatter.string(from: event.startDate)
            let endFormatter = DateFormatter()
            endFormatter.dateFormat = "HH:mm"
            let endStr = endFormatter.string(from: event.endDate)
            print("  [\(startStr) - \(endStr)] \(event.title ?? "(No title)")")
        }

        if let location = event.location, !location.isEmpty {
            print("    Location: \(location)")
        }
    }
}

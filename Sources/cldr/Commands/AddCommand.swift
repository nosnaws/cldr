import ArgumentParser
import Foundation

struct AddCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "add",
        abstract: "Create a new calendar event"
    )

    @Argument(help: "Event title")
    var title: String

    @Option(name: .long, help: "Calendar name (required)")
    var calendar: String

    @Option(name: .long, help: "Start date/time (e.g., 2024-01-15 10:00, tomorrow 10:00)")
    var start: String

    @Option(name: .long, help: "End date/time")
    var end: String?

    @Flag(name: .long, help: "Create an all-day event")
    var allDay: Bool = false

    @Option(name: .long, help: "Event location")
    var location: String?

    @Option(name: .long, help: "Event notes")
    var notes: String?

    @Flag(name: .long, help: "Output as JSON")
    var json: Bool = false

    func validate() throws {
        if !allDay && end == nil {
            throw ValidationError("Either --end or --all-day must be specified")
        }
    }

    func run() async throws {
        let manager = CalendarManager.shared
        try await manager.ensureAccess()

        guard let startDate = DateParser.parse(start) else {
            throw ValidationError("Invalid start date format: \(start)")
        }

        let endDate: Date
        if allDay {
            // For all-day events, end is the next day
            endDate = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: startDate))!
        } else {
            guard let endStr = end, let parsed = DateParser.parse(endStr) else {
                throw ValidationError("Invalid end date format: \(end ?? "")")
            }
            endDate = parsed
        }

        if startDate >= endDate {
            throw CalendarError.invalidDateRange
        }

        let event = try manager.createEvent(
            title: title,
            start: allDay ? Calendar.current.startOfDay(for: startDate) : startDate,
            end: endDate,
            calendarName: calendar,
            allDay: allDay,
            location: location,
            notes: notes
        )

        if json {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            let calendarEvent = CalendarEvent(from: event)
            let data = try encoder.encode(calendarEvent)
            print(String(data: data, encoding: .utf8)!)
        } else {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"

            print("Event created successfully!")
            print("  Title: \(event.title ?? title)")
            print("  Calendar: \(event.calendar.title)")
            if event.isAllDay {
                dateFormatter.dateFormat = "yyyy-MM-dd"
                print("  Date: \(dateFormatter.string(from: event.startDate)) (all-day)")
            } else {
                print("  Start: \(dateFormatter.string(from: event.startDate))")
                print("  End: \(dateFormatter.string(from: event.endDate))")
            }
            if let loc = event.location, !loc.isEmpty {
                print("  Location: \(loc)")
            }
        }
    }
}

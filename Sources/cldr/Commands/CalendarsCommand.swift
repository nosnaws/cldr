import ArgumentParser
import EventKit
import Foundation

struct CalendarsCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "calendars",
        abstract: "List all available calendars"
    )

    @Flag(name: .long, help: "Output as JSON")
    var json: Bool = false

    func run() async throws {
        let manager = CalendarManager.shared
        try await manager.ensureAccess()

        let calendars = manager.getCalendars().sorted { $0.title < $1.title }

        if json {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let calendarInfos = calendars.map { CalendarInfo(from: $0) }
            let data = try encoder.encode(calendarInfos)
            print(String(data: data, encoding: .utf8)!)
        } else {
            if calendars.isEmpty {
                print("No calendars found.")
            } else {
                print("Available calendars:\n")
                for calendar in calendars {
                    let typeStr = formatCalendarType(calendar.type)
                    print("  \(calendar.title) (\(typeStr))")
                }
            }
        }
    }

    private func formatCalendarType(_ type: EKCalendarType) -> String {
        switch type {
        case .local: return "Local"
        case .calDAV: return "CalDAV"
        case .exchange: return "Exchange"
        case .subscription: return "Subscription"
        case .birthday: return "Birthday"
        @unknown default: return "Unknown"
        }
    }
}

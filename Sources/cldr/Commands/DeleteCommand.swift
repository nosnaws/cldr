import ArgumentParser
import Foundation

struct DeleteCommand: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "delete",
        abstract: "Delete a calendar event"
    )

    @Argument(help: "Event ID (use 'cldr list --json' to find event IDs)")
    var eventId: String

    func run() async throws {
        let manager = CalendarManager.shared
        try await manager.ensureAccess()

        guard let event = manager.findEvent(byId: eventId) else {
            throw CalendarError.eventNotFound(eventId)
        }

        let title = event.title ?? "(No title)"
        let calendar = event.calendar.title

        try manager.deleteEvent(event)

        print("Event deleted successfully!")
        print("  Title: \(title)")
        print("  Calendar: \(calendar)")
    }
}

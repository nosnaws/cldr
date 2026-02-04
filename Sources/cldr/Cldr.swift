import ArgumentParser
import Foundation

@main
struct Cldr: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "cldr",
        abstract: "A CLI tool for managing Apple Calendar events",
        version: "1.0.0",
        subcommands: [
            CalendarsCommand.self,
            ListCommand.self,
            AddCommand.self,
            DeleteCommand.self,
        ]
    )
}

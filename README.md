# cldr

A command-line interface for managing Apple Calendar events using EventKit.

## Installation

```bash
git clone https://github.com/yourusername/cldr.git
cd cldr
swift build -c release
cp .build/release/cldr /usr/local/bin/
```

On first run, macOS will prompt you to grant calendar access.

## Usage

### List Calendars

```bash
cldr calendars              # List all available calendars
cldr calendars --json       # Output as JSON
```

### List Events

The `--calendar` flag is required. You must also specify a date filter.

```bash
# Preset filters
cldr list --calendar "Work" --today
cldr list --calendar "Work" --next-hour
cldr list --calendar "Work" --next-week
cldr list --calendar "Work" --next-month

# Custom date range
cldr list --calendar "Work" --start "2024-01-01" --end "2024-01-31"

# Flexible date formats
cldr list --calendar "Work" --start tomorrow --end "+1w"
cldr list --calendar "Work" --start "+2h" --end "+4h"

# JSON output
cldr list --calendar "Work" --today --json
```

### Add Events

```bash
# Timed event
cldr add "Team meeting" --calendar "Work" --start "2024-01-15 10:00" --end "2024-01-15 11:00"

# All-day event
cldr add "Conference" --calendar "Work" --start "2024-01-20" --all-day

# With location and notes
cldr add "Lunch" --calendar "Personal" --start "tomorrow 12:00" --end "tomorrow 13:00" \
    --location "Cafe downtown" --notes "Try the pasta"

# JSON output
cldr add "Meeting" --calendar "Work" --start "tomorrow 10:00" --end "tomorrow 11:00" --json
```

### Delete Events

```bash
# Get event ID from list command
cldr list --calendar "Work" --today --json

# Delete by ID
cldr delete "EVENT-ID-HERE"
```

## Date Formats

cldr supports flexible date parsing:

| Format | Example | Description |
|--------|---------|-------------|
| ISO 8601 | `2024-01-15T10:00:00` | Full ISO format |
| Date + time | `2024-01-15 10:00` | Date with time |
| Date only | `2024-01-15` | Start of day |
| Relative words | `today`, `tomorrow`, `yesterday` | Relative to now |
| Relative offsets | `+1h`, `+2d`, `+1w`, `+1m` | Hours, days, weeks, months from now |
| Combined | `tomorrow 10:00` | Relative word with time |

## JSON Output

All commands support `--json` for machine-readable output:

```bash
cldr calendars --json
cldr list --calendar "Work" --today --json
cldr add "Meeting" --calendar "Work" --start "tomorrow 10:00" --end "tomorrow 11:00" --json
```

## Requirements

- macOS 13.0+
- Swift 5.9+
- Calendar access permission

## License

MIT

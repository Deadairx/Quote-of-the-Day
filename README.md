# Quote of the Day

An iOS app that displays a daily inspirational quote with a companion home screen widget.

## Features

- **Daily Quote Display**: Shows an inspirational quote that changes at midnight
- **Home Screen Widget**: Add the quote of the day to your home screen in three sizes (small, medium, large)
- **Local Quote Store**: 31 curated quotes from famous thinkers and leaders
- **Consistent Quote Selection**: The same quote is displayed throughout the day, changing only at midnight

## Requirements

- iOS 17.5+
- Xcode 15.4+
- Swift 5.0+

## Installation

1. Clone the repository
2. Open `Quote of the Day.xcodeproj` in Xcode
3. Build and run on a simulator or device

## Architecture

The app follows a clean architecture with dependency injection for testability.

### Project Structure

```
Quote of the Day/
├── Models/
│   └── Quote.swift              # Quote data model
├── Services/
│   ├── QuoteStore.swift         # Local quote storage
│   └── QuoteOfTheDayService.swift # Quote selection logic
├── ContentView.swift            # Main app view
└── Quote_of_the_DayApp.swift    # App entry point

QuoteWidget/
├── QuoteWidget.swift            # Widget implementation
├── QuoteWidgetBundle.swift      # Widget bundle
└── Info.plist                   # Widget configuration
```

## API Documentation

### Quote

A simple data model representing a quote with its text and author.

```swift
struct Quote: Identifiable, Codable, Equatable {
    let id: UUID
    let text: String
    let author: String
}
```

**Properties:**
- `id`: Unique identifier for the quote
- `text`: The quote text content
- `author`: Attribution for the quote

**Initialization:**
```swift
let quote = Quote(text: "Stay hungry, stay foolish.", author: "Steve Jobs")
// Or with a custom ID
let quote = Quote(id: UUID(), text: "...", author: "...")
```

---

### QuoteStoreProtocol

Protocol defining the interface for quote storage.

```swift
protocol QuoteStoreProtocol {
    var quotes: [Quote] { get }
    func quote(at index: Int) -> Quote?
    var count: Int { get }
}
```

**Properties:**
- `quotes`: Array of all available quotes
- `count`: Total number of quotes in the store

**Methods:**
- `quote(at:)`: Returns the quote at the specified index, or `nil` if index is out of bounds

---

### QuoteStore

Default implementation of `QuoteStoreProtocol` with a local collection of quotes.

```swift
final class QuoteStore: QuoteStoreProtocol {
    static let shared: QuoteStore

    init(quotes: [Quote]? = nil)

    var quotes: [Quote] { get }
    var count: Int { get }
    func quote(at index: Int) -> Quote?
}
```

**Usage:**
```swift
// Use the shared singleton
let store = QuoteStore.shared

// Or create a custom store
let customQuotes = [Quote(text: "Custom", author: "Me")]
let customStore = QuoteStore(quotes: customQuotes)
```

---

### DateProviderProtocol

Protocol for date-related operations, enabling testability through dependency injection.

```swift
protocol DateProviderProtocol {
    var now: Date { get }
    func startOfDay(for date: Date) -> Date
}
```

**Properties:**
- `now`: The current date and time

**Methods:**
- `startOfDay(for:)`: Returns midnight (00:00:00) for the given date

---

### SystemDateProvider

Default implementation of `DateProviderProtocol` using the system calendar.

```swift
struct SystemDateProvider: DateProviderProtocol {
    init(calendar: Calendar = .current)

    var now: Date { get }
    func startOfDay(for date: Date) -> Date
}
```

---

### QuoteOfTheDayServiceProtocol

Protocol defining the quote of the day service operations.

```swift
protocol QuoteOfTheDayServiceProtocol {
    func getQuoteOfTheDay() -> Quote
    func getQuoteIndex(for date: Date) -> Int
}
```

**Methods:**
- `getQuoteOfTheDay()`: Returns today's quote
- `getQuoteIndex(for:)`: Returns the deterministic quote index for a given date

---

### QuoteOfTheDayService

Main service that provides the quote of the day with midnight-based rotation.

```swift
final class QuoteOfTheDayService: QuoteOfTheDayServiceProtocol {
    static let shared: QuoteOfTheDayService
    static let appGroupIdentifier: String

    init(
        quoteStore: QuoteStoreProtocol = QuoteStore.shared,
        dateProvider: DateProviderProtocol = SystemDateProvider(),
        userDefaults: UserDefaults? = nil
    )

    func getQuoteOfTheDay() -> Quote
    func getQuoteIndex(for date: Date) -> Int
}
```

**Usage:**
```swift
// Get today's quote
let service = QuoteOfTheDayService.shared
let quote = service.getQuoteOfTheDay()
print("\(quote.text) — \(quote.author)")
```

**Behavior:**
- Returns the same quote throughout the day
- Changes to a new quote at midnight (local time)
- Uses deterministic selection based on date for consistency
- Caches the selected quote for performance

**App Group:**
The service uses an App Group (`group.com.quoteoftheday.shared`) for sharing data between the main app and widget extension.

---

## Widget

The app includes a WidgetKit extension that displays the quote of the day on the home screen.

### Supported Sizes

| Size | Description |
|------|-------------|
| Small | Compact view with quote text and author |
| Medium | Horizontal layout with quote icon |
| Large | Centered layout with larger text |

### Timeline

The widget automatically refreshes at midnight to display the new quote of the day.

---

## Testing

The project includes comprehensive unit tests with >80% code coverage.

### Test Categories

1. **QuoteTests**: Tests for the Quote model
   - Initialization
   - Equality
   - Codable conformance

2. **QuoteStoreTests**: Tests for quote storage
   - Default quotes availability
   - Index bounds checking
   - Custom quote stores

3. **QuoteOfTheDayServiceTests**: Tests for the main service
   - Quote consistency within a day
   - Quote change at midnight
   - Deterministic selection
   - Caching behavior
   - Edge cases (empty store)

4. **SystemDateProviderTests**: Tests for date operations
   - Current date retrieval
   - Start of day calculation

### Running Tests

```bash
# Using xcodebuild
xcodebuild test -project "Quote of the Day.xcodeproj" \
  -scheme "Quote of the Day" \
  -destination "platform=iOS Simulator,name=iPhone 15"

# Or use Xcode's Test Navigator (Cmd+6)
```

---

## License

MIT License

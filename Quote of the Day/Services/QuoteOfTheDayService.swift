//
//  QuoteOfTheDayService.swift
//  Quote of the Day
//
//  Created by Cody Arnold on 12/7/25.
//

import Foundation

/// Protocol for date-related operations, enabling testability.
protocol DateProviderProtocol {
    var now: Date { get }
    func startOfDay(for date: Date) -> Date
}

/// Default date provider using the system calendar.
struct SystemDateProvider: DateProviderProtocol {
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    var now: Date {
        Date()
    }

    func startOfDay(for date: Date) -> Date {
        calendar.startOfDay(for: date)
    }
}

/// Protocol defining quote of the day service operations.
protocol QuoteOfTheDayServiceProtocol {
    func getQuoteOfTheDay() -> Quote
    func getQuoteIndex(for date: Date) -> Int
}

/// Service that provides a consistent quote of the day that changes at midnight.
final class QuoteOfTheDayService: QuoteOfTheDayServiceProtocol {
    static let shared = QuoteOfTheDayService()

    private let quoteStore: QuoteStoreProtocol
    private let dateProvider: DateProviderProtocol
    private let userDefaults: UserDefaults

    static let appGroupIdentifier = "group.com.quoteoftheday.shared"
    private static let lastQuoteDateKey = "lastQuoteDate"
    private static let lastQuoteIndexKey = "lastQuoteIndex"

    init(
        quoteStore: QuoteStoreProtocol = QuoteStore.shared,
        dateProvider: DateProviderProtocol = SystemDateProvider(),
        userDefaults: UserDefaults? = nil
    ) {
        self.quoteStore = quoteStore
        self.dateProvider = dateProvider
        self.userDefaults = userDefaults ?? UserDefaults(suiteName: Self.appGroupIdentifier) ?? .standard
    }

    /// Returns the quote of the day. The quote changes only at midnight.
    func getQuoteOfTheDay() -> Quote {
        let index = getQuoteIndex(for: dateProvider.now)
        return quoteStore.quote(at: index) ?? Quote(text: "Every day is a new beginning.", author: "Unknown")
    }

    /// Calculates a deterministic quote index for a given date.
    /// Uses the day of year to ensure consistency and changes at midnight.
    func getQuoteIndex(for date: Date) -> Int {
        let startOfDay = dateProvider.startOfDay(for: date)
        let cachedDate = userDefaults.object(forKey: Self.lastQuoteDateKey) as? Date
        let cachedIndex = userDefaults.integer(forKey: Self.lastQuoteIndexKey)

        // If we have a cached quote for today, return it
        if let cachedDate = cachedDate,
           dateProvider.startOfDay(for: cachedDate) == startOfDay,
           cachedIndex >= 0 && cachedIndex < quoteStore.count {
            return cachedIndex
        }

        // Calculate a new index based on the date
        let index = calculateIndexForDate(startOfDay)

        // Cache the result
        userDefaults.set(startOfDay, forKey: Self.lastQuoteDateKey)
        userDefaults.set(index, forKey: Self.lastQuoteIndexKey)

        return index
    }

    /// Calculates a deterministic index based on the date.
    private func calculateIndexForDate(_ date: Date) -> Int {
        guard quoteStore.count > 0 else { return 0 }

        // Use the number of days since a reference date to get a deterministic index
        let referenceDate = Date(timeIntervalSince1970: 0)
        let daysSinceReference = Calendar.current.dateComponents([.day], from: referenceDate, to: date).day ?? 0

        return abs(daysSinceReference) % quoteStore.count
    }
}

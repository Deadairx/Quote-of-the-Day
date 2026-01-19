//
//  Quote_of_the_DayTests.swift
//  Quote of the DayTests
//
//  Created by Cody Arnold on 12/7/25.
//

import XCTest
@testable import Quote_of_the_Day

// MARK: - Mock Date Provider

final class MockDateProvider: DateProviderProtocol {
    var mockDate: Date
    private let calendar: Calendar

    init(date: Date = Date(), calendar: Calendar = .current) {
        self.mockDate = date
        self.calendar = calendar
    }

    var now: Date {
        mockDate
    }

    func startOfDay(for date: Date) -> Date {
        calendar.startOfDay(for: date)
    }
}

// MARK: - Quote Tests

final class QuoteTests: XCTestCase {

    func testQuoteInitialization() {
        let quote = Quote(text: "Test quote", author: "Test Author")

        XCTAssertEqual(quote.text, "Test quote")
        XCTAssertEqual(quote.author, "Test Author")
        XCTAssertNotNil(quote.id)
    }

    func testQuoteWithCustomId() {
        let customId = UUID()
        let quote = Quote(id: customId, text: "Test", author: "Author")

        XCTAssertEqual(quote.id, customId)
    }

    func testQuoteEquality() {
        let id = UUID()
        let quote1 = Quote(id: id, text: "Same quote", author: "Same Author")
        let quote2 = Quote(id: id, text: "Same quote", author: "Same Author")

        XCTAssertEqual(quote1, quote2)
    }

    func testQuoteInequality() {
        let quote1 = Quote(text: "Quote 1", author: "Author 1")
        let quote2 = Quote(text: "Quote 2", author: "Author 2")

        XCTAssertNotEqual(quote1, quote2)
    }

    func testQuoteCodable() throws {
        let originalQuote = Quote(text: "Encodable quote", author: "Coder")
        let encoder = JSONEncoder()
        let data = try encoder.encode(originalQuote)

        let decoder = JSONDecoder()
        let decodedQuote = try decoder.decode(Quote.self, from: data)

        XCTAssertEqual(originalQuote, decodedQuote)
    }
}

// MARK: - QuoteStore Tests

final class QuoteStoreTests: XCTestCase {

    func testDefaultQuotesNotEmpty() {
        let store = QuoteStore.shared

        XCTAssertFalse(store.quotes.isEmpty)
        XCTAssertGreaterThan(store.count, 0)
    }

    func testQuoteStoreCount() {
        let store = QuoteStore.shared

        XCTAssertEqual(store.count, store.quotes.count)
    }

    func testQuoteAtValidIndex() {
        let store = QuoteStore.shared

        let quote = store.quote(at: 0)

        XCTAssertNotNil(quote)
    }

    func testQuoteAtInvalidIndex() {
        let store = QuoteStore.shared

        let quoteBelowZero = store.quote(at: -1)
        let quoteAboveMax = store.quote(at: store.count + 1)

        XCTAssertNil(quoteBelowZero)
        XCTAssertNil(quoteAboveMax)
    }

    func testCustomQuoteStore() {
        let customQuotes = [
            Quote(text: "Custom quote 1", author: "Author 1"),
            Quote(text: "Custom quote 2", author: "Author 2")
        ]
        let store = QuoteStore(quotes: customQuotes)

        XCTAssertEqual(store.count, 2)
        XCTAssertEqual(store.quote(at: 0)?.text, "Custom quote 1")
        XCTAssertEqual(store.quote(at: 1)?.text, "Custom quote 2")
    }

    func testDefaultQuotesContainExpectedContent() {
        let store = QuoteStore.shared

        let hasJobsQuote = store.quotes.contains { $0.author.contains("Steve Jobs") }
        XCTAssertTrue(hasJobsQuote)
    }

    func testAllQuotesHaveNonEmptyTextAndAuthor() {
        let store = QuoteStore.shared

        for quote in store.quotes {
            XCTAssertFalse(quote.text.isEmpty, "Quote text should not be empty")
            XCTAssertFalse(quote.author.isEmpty, "Quote author should not be empty")
        }
    }
}

// MARK: - QuoteOfTheDayService Tests

final class QuoteOfTheDayServiceTests: XCTestCase {

    var mockDateProvider: MockDateProvider!
    var testUserDefaults: UserDefaults!

    override func setUpWithError() throws {
        mockDateProvider = MockDateProvider()
        testUserDefaults = UserDefaults(suiteName: "TestSuite")
        testUserDefaults.removePersistentDomain(forName: "TestSuite")
    }

    override func tearDownWithError() throws {
        testUserDefaults.removePersistentDomain(forName: "TestSuite")
        testUserDefaults = nil
        mockDateProvider = nil
    }

    func testGetQuoteOfTheDayReturnsQuote() {
        let service = QuoteOfTheDayService(
            quoteStore: QuoteStore.shared,
            dateProvider: mockDateProvider,
            userDefaults: testUserDefaults
        )

        let quote = service.getQuoteOfTheDay()

        XCTAssertFalse(quote.text.isEmpty)
        XCTAssertFalse(quote.author.isEmpty)
    }

    func testSameDayReturnsSameQuote() {
        let fixedDate = Date()
        mockDateProvider.mockDate = fixedDate

        let service = QuoteOfTheDayService(
            quoteStore: QuoteStore.shared,
            dateProvider: mockDateProvider,
            userDefaults: testUserDefaults
        )

        let quote1 = service.getQuoteOfTheDay()
        let quote2 = service.getQuoteOfTheDay()

        XCTAssertEqual(quote1, quote2)
    }

    func testDifferentDaysReturnDifferentQuotes() {
        let calendar = Calendar.current
        let today = Date()
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!

        let service = QuoteOfTheDayService(
            quoteStore: QuoteStore.shared,
            dateProvider: mockDateProvider,
            userDefaults: testUserDefaults
        )

        mockDateProvider.mockDate = today
        let todayQuote = service.getQuoteOfTheDay()

        // Clear cache to simulate new day
        testUserDefaults.removePersistentDomain(forName: "TestSuite")

        mockDateProvider.mockDate = tomorrow
        let tomorrowQuote = service.getQuoteOfTheDay()

        // They should be different (unless by chance the index wraps to same)
        // With 31 quotes, consecutive days will have different indices
        XCTAssertNotEqual(todayQuote, tomorrowQuote)
    }

    func testQuoteIndexIsDeterministic() {
        let fixedDate = Date(timeIntervalSince1970: 1700000000) // A fixed timestamp

        let service = QuoteOfTheDayService(
            quoteStore: QuoteStore.shared,
            dateProvider: mockDateProvider,
            userDefaults: testUserDefaults
        )

        mockDateProvider.mockDate = fixedDate
        let index1 = service.getQuoteIndex(for: fixedDate)

        // Create new service with fresh user defaults
        let newUserDefaults = UserDefaults(suiteName: "TestSuite2")
        newUserDefaults?.removePersistentDomain(forName: "TestSuite2")

        let service2 = QuoteOfTheDayService(
            quoteStore: QuoteStore.shared,
            dateProvider: mockDateProvider,
            userDefaults: newUserDefaults!
        )

        let index2 = service2.getQuoteIndex(for: fixedDate)

        XCTAssertEqual(index1, index2)

        newUserDefaults?.removePersistentDomain(forName: "TestSuite2")
    }

    func testQuoteIndexWithinBounds() {
        let store = QuoteStore.shared
        let service = QuoteOfTheDayService(
            quoteStore: store,
            dateProvider: mockDateProvider,
            userDefaults: testUserDefaults
        )

        // Test multiple dates
        for dayOffset in 0..<100 {
            let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: Date())!
            mockDateProvider.mockDate = date

            // Clear cache
            testUserDefaults.removePersistentDomain(forName: "TestSuite")

            let index = service.getQuoteIndex(for: date)
            XCTAssertGreaterThanOrEqual(index, 0)
            XCTAssertLessThan(index, store.count)
        }
    }

    func testMidnightBehavior() {
        let calendar = Calendar.current

        // Create a date at 11:59 PM
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = 23
        components.minute = 59
        components.second = 59
        let beforeMidnight = calendar.date(from: components)!

        // Create a date at 12:00 AM the next day
        components.day! += 1
        components.hour = 0
        components.minute = 0
        components.second = 0
        let afterMidnight = calendar.date(from: components)!

        let service = QuoteOfTheDayService(
            quoteStore: QuoteStore.shared,
            dateProvider: mockDateProvider,
            userDefaults: testUserDefaults
        )

        mockDateProvider.mockDate = beforeMidnight
        let quoteBeforeMidnight = service.getQuoteOfTheDay()

        // Clear cache
        testUserDefaults.removePersistentDomain(forName: "TestSuite")

        mockDateProvider.mockDate = afterMidnight
        let quoteAfterMidnight = service.getQuoteOfTheDay()

        // Quotes should be different after midnight
        XCTAssertNotEqual(quoteBeforeMidnight, quoteAfterMidnight)
    }

    func testEmptyQuoteStoreFallback() {
        let emptyStore = QuoteStore(quotes: [])
        let service = QuoteOfTheDayService(
            quoteStore: emptyStore,
            dateProvider: mockDateProvider,
            userDefaults: testUserDefaults
        )

        let quote = service.getQuoteOfTheDay()

        // Should return fallback quote
        XCTAssertEqual(quote.text, "Every day is a new beginning.")
        XCTAssertEqual(quote.author, "Unknown")
    }

    func testCachingWorks() {
        let service = QuoteOfTheDayService(
            quoteStore: QuoteStore.shared,
            dateProvider: mockDateProvider,
            userDefaults: testUserDefaults
        )

        let fixedDate = Date()
        mockDateProvider.mockDate = fixedDate

        // Get quote - this should cache it
        let firstCall = service.getQuoteIndex(for: fixedDate)

        // Get quote again - should use cache
        let secondCall = service.getQuoteIndex(for: fixedDate)

        XCTAssertEqual(firstCall, secondCall)
    }
}

// MARK: - DateProvider Tests

final class SystemDateProviderTests: XCTestCase {

    func testNowReturnsCurrentDate() {
        let provider = SystemDateProvider()
        let before = Date()
        let now = provider.now
        let after = Date()

        XCTAssertGreaterThanOrEqual(now, before)
        XCTAssertLessThanOrEqual(now, after)
    }

    func testStartOfDay() {
        let provider = SystemDateProvider()
        let calendar = Calendar.current

        var components = DateComponents()
        components.year = 2024
        components.month = 6
        components.day = 15
        components.hour = 14
        components.minute = 30
        let testDate = calendar.date(from: components)!

        let startOfDay = provider.startOfDay(for: testDate)

        let resultComponents = calendar.dateComponents([.hour, .minute, .second], from: startOfDay)
        XCTAssertEqual(resultComponents.hour, 0)
        XCTAssertEqual(resultComponents.minute, 0)
        XCTAssertEqual(resultComponents.second, 0)
    }
}

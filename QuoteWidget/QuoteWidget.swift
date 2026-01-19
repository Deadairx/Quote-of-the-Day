//
//  QuoteWidget.swift
//  QuoteWidget
//
//  Created by Cody Arnold on 12/7/25.
//

import WidgetKit
import SwiftUI

struct QuoteEntry: TimelineEntry {
    let date: Date
    let quote: Quote
}

struct QuoteTimelineProvider: TimelineProvider {
    private let quoteService = QuoteOfTheDayService.shared

    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(
            date: Date(),
            quote: Quote(text: "The only way to do great work is to love what you do.", author: "Steve Jobs")
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> Void) {
        let entry = QuoteEntry(
            date: Date(),
            quote: quoteService.getQuoteOfTheDay()
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> Void) {
        let currentDate = Date()
        let quote = quoteService.getQuoteOfTheDay()

        let entry = QuoteEntry(date: currentDate, quote: quote)

        // Calculate midnight for the next day
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        let nextMidnight = calendar.startOfDay(for: tomorrow)

        let timeline = Timeline(entries: [entry], policy: .after(nextMidnight))
        completion(timeline)
    }
}

struct QuoteWidgetEntryView: View {
    var entry: QuoteEntry
    @Environment(\.widgetFamily) var widgetFamily

    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            smallWidget
        case .systemMedium:
            mediumWidget
        case .systemLarge:
            largeWidget
        default:
            mediumWidget
        }
    }

    private var smallWidget: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: "quote.opening")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(entry.quote.text)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(5)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)

            Text("— \(entry.quote.author)")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumWidget: some View {
        HStack(spacing: 12) {
            Image(systemName: "quote.opening")
                .font(.title2)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Text(entry.quote.text)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(3)

                Text("— \(entry.quote.author)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var largeWidget: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "quote.opening")
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text(entry.quote.text)
                .font(.title3)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .lineLimit(8)
                .padding(.horizontal)

            Text("— \(entry.quote.author)")
                .font(.body)
                .foregroundStyle(.secondary)
                .italic()

            Spacer()
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct QuoteWidget: Widget {
    let kind: String = "QuoteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: QuoteTimelineProvider()) { entry in
            QuoteWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Quote of the Day")
        .description("Displays today's inspirational quote.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

#Preview(as: .systemSmall) {
    QuoteWidget()
} timeline: {
    QuoteEntry(date: .now, quote: Quote(text: "The only way to do great work is to love what you do.", author: "Steve Jobs"))
}

#Preview(as: .systemMedium) {
    QuoteWidget()
} timeline: {
    QuoteEntry(date: .now, quote: Quote(text: "The only way to do great work is to love what you do.", author: "Steve Jobs"))
}

#Preview(as: .systemLarge) {
    QuoteWidget()
} timeline: {
    QuoteEntry(date: .now, quote: Quote(text: "The only way to do great work is to love what you do.", author: "Steve Jobs"))
}

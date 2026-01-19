//
//  ContentView.swift
//  Quote of the Day
//
//  Created by Cody Arnold on 12/7/25.
//

import SwiftUI

struct ContentView: View {
    private let quoteService: QuoteOfTheDayServiceProtocol

    init(quoteService: QuoteOfTheDayServiceProtocol = QuoteOfTheDayService.shared) {
        self.quoteService = quoteService
    }

    private var quote: Quote {
        quoteService.getQuoteOfTheDay()
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: geometry.size.height * 0.15)

                    Image(systemName: "quote.opening")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)

                    Text(quote.text)
                        .font(.title2)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Text("— \(quote.author)")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .italic()

                    Spacer(minLength: geometry.size.height * 0.15)
                }
                .frame(minWidth: geometry.size.width, minHeight: geometry.size.height)
            }
        }
        .background(Color(.systemBackground))
    }
}

#Preview {
    ContentView()
}

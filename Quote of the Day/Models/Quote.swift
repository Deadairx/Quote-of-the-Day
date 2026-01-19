//
//  Quote.swift
//  Quote of the Day
//
//  Created by Cody Arnold on 12/7/25.
//

import Foundation

/// A quote with its text and author attribution.
struct Quote: Identifiable, Codable, Equatable {
    let id: UUID
    let text: String
    let author: String

    init(id: UUID = UUID(), text: String, author: String) {
        self.id = id
        self.text = text
        self.author = author
    }
}

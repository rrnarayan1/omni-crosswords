//
//  EmojiDatabase.swift
//  crosswords
//
//  Created by Rohan Narayan on 11/27/26.
//  Copyright © 2026 Rohan Narayan. All rights reserved.
//

import Foundation

struct EmojiEntry: Decodable {
    let en: String?
    let alias: [String]?
}

final class EmojiDatabase {
    static let shared = EmojiDatabase()

    // Maps full colon-wrapped shortcode (e.g. ":1st_place_medal:") -> Unicode emoji ("🥇")
    private let lookup: [String: String]

    private init() {
        guard let url = Bundle.main.url(forResource: "emoji", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let entries = try? JSONDecoder().decode([String: EmojiEntry].self, from: data)
        else {
            self.lookup = [:]
            return
        }

        var map: [String: String] = [:]
        for (emoji, entry) in entries {
            if let primary = entry.en {
                map[primary] = emoji
            }
            if let aliases = entry.alias {
                for alias in aliases {
                    map[alias] = emoji
                }
            }
        }
        self.lookup = map
    }

    func replaceShortcodes(in text: String) -> String {
        // Matches :shortcode: strings
        let regex = /:[^\s:]+:/
        return text.replacing(regex) { match in
            let fullShortcode = String(match.output)
            return lookup[fullShortcode] ?? fullShortcode
        }
    }
}

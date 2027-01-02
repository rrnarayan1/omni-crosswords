//
//  DataUtils.swift
//  crosswords
//
//  Created by Rohan Narayan on 1/6/26.
//  Copyright © 2020 Rohan Narayan. All rights reserved.
//

import FirebaseCore
import FirebaseFirestore
import Foundation

class DataUtils {
    static func jsonToCrossword(crossword: Crossword, data: DocumentSnapshot) {
        crossword.length = data.get("width") as! Int16
        crossword.height = data.get("height") as! Int16
        crossword.author = data.get("author") as? String
        crossword.notes = data.get("notes") as? String
        crossword.copyright = data.get("copyright") as? String
        crossword.outletName = data.get("crossword_outlet_name") as? String
        crossword.title = data.get("title") as? String
        crossword.date = (data.get("date") as! Timestamp).dateValue()
        crossword.id = data.documentID
        crossword.clues = data.get("clues") as? [String: String]
        crossword.solution = data.get("solution") as? [String]
        let symbols = data.get("symbols") as? [Int]
        crossword.symbols = symbols
        let tagToCluesList = data.get("tag_to_clue_map") as? [[String: String]]
        crossword.tagToCluesMap = tagToCluesList
        crossword.solved = false
        crossword.isHidden = false
        crossword.addedTime = Date().timeIntervalSince1970
        crossword.versionId = data.get("version") == nil ? 0 : data.get("version") as! Int16

        crossword.clueToTagsMap = DataUtils.buildClueToTagsMap(tagToCluesList: tagToCluesList!)
        crossword.entry = DataUtils.buildStarterEntry(symbols: symbols!)
        crossword.helpTracking = Array(repeating: false, count: symbols!.count)
        crossword.clueToExtraHighlightMap = DataUtils.buildClueToExtraHighlightMap(clueMap: crossword.clues!, clueToTagsMap: crossword.clueToTagsMap!)
    }

    static func jsonToCrossword(crossword: Crossword, data: CrosswordResponse) {
        crossword.length = Int16(data.width)
        crossword.height = Int16(data.height)
        crossword.author = data.author
        crossword.notes = data.notes
        crossword.copyright = data.copyright
        crossword.outletName = data.crossword_outlet_name
        crossword.title = data.title
        crossword.date = NSDate(timeIntervalSince1970: TimeInterval(data.date)) as Date?
        crossword.id = data.crossword_outlet_name + String(data.solution.joined(separator: ",").hashValue)
        crossword.clues = data.clues
        crossword.solution = data.solution
        let symbols = data.symbols
        crossword.symbols = symbols
        let tagToCluesList = data.tag_to_clue_map
        crossword.tagToCluesMap = tagToCluesList
        crossword.solved = false
        crossword.isHidden = false
        crossword.addedTime = Date().timeIntervalSince1970
        crossword.versionId = 0

        crossword.clueToTagsMap = DataUtils.buildClueToTagsMap(tagToCluesList: tagToCluesList)
        crossword.entry = DataUtils.buildStarterEntry(symbols: symbols)
        crossword.helpTracking = Array(repeating: false, count: symbols.count)
        crossword.clueToExtraHighlightMap = DataUtils.buildClueToExtraHighlightMap(clueMap: crossword.clues!, clueToTagsMap: crossword.clueToTagsMap!)
    }

    static func buildSampleCrossword(crossword: Crossword, resourceName: String) {
        if let url = Bundle.main.url(forResource: resourceName, withExtension: "json"),
            let data = try? Data(contentsOf: url)
        {
            let decoder = JSONDecoder()
            do {
                let jsonData = try decoder.decode(JsonSampleData.self, from: data)

                crossword.length = Int16(jsonData.width)
                crossword.height = Int16(jsonData.height)
                crossword.author = jsonData.author
                crossword.notes = jsonData.notes
                crossword.copyright = jsonData.copyright
                crossword.outletName = jsonData.crossword_outlet_name
                crossword.title = jsonData.title
                crossword.date = Date(timeIntervalSince1970: TimeInterval(jsonData.date))
                crossword.id = jsonData.id
                crossword.clues = jsonData.clues
                crossword.solution = jsonData.solution
                let symbols = jsonData.symbols
                crossword.symbols = symbols
                let tagToCluesList = jsonData.tag_to_clue_map
                crossword.tagToCluesMap = tagToCluesList
                crossword.solved = false
                crossword.isHidden = false
                crossword.addedTime = Date().timeIntervalSince1970
                crossword.versionId = 0

                crossword.clueToTagsMap = DataUtils.buildClueToTagsMap(tagToCluesList: tagToCluesList)
                crossword.entry = DataUtils.buildStarterEntry(symbols: symbols)
                crossword.helpTracking = Array(repeating: false, count: symbols.count)
                crossword.clueToExtraHighlightMap = DataUtils.buildClueToExtraHighlightMap(clueMap: crossword.clues!, clueToTagsMap: crossword.clueToTagsMap!)
            } catch {
                print(error.localizedDescription)
            }
        }
    }

    static func buildSolvedCrossword(solvedCrossword: SolvedCrossword, crossword: Crossword) {
        solvedCrossword.date = crossword.date
        solvedCrossword.id = crossword.id
        solvedCrossword.solveTime = crossword.solvedTime
        solvedCrossword.outletName = crossword.outletName
        solvedCrossword.numClues = Int32(crossword.clues!.count)
    }

    private static func buildStarterEntry(symbols: [Int]) -> [String] {
        var entry = Array(repeating: "", count: symbols.count)
        for i in 0..<symbols.count {
            if symbols[i] == -1 {
                entry[i] = "."
            }
        }
        return entry
    }

    private static func buildClueToTagsMap(tagToCluesList: [[String: String]]) -> [String: [Int]] {
        var clueToTagsMap: [String: [Int]] = [:]
        for tag in 0..<tagToCluesList.count {
            for dir in ["A", "D"] {
                if tagToCluesList[tag].count > 0 {
                    let clue: String? = tagToCluesList[tag][dir]
                    if clue != nil {
                        if clueToTagsMap[clue!] == nil {
                            clueToTagsMap[clue!] = []
                        }
                        clueToTagsMap[clue!]?.append(tag)
                    }
                }
            }
        }
        return clueToTagsMap
    }

    private static func buildClueToExtraHighlightMap(clueMap: [String: String], clueToTagsMap: [String: [Int]]) -> [String: [Int]] {
        var clueToExtraHighlightMap: [String: [Int]] = [:]
        for (clueId, clue) in clueMap {
            clueToExtraHighlightMap[clueId] = []
            DataUtils.extractClueReferences(clue: clue).forEach {
                clueToExtraHighlightMap[clueId]?.append(contentsOf: clueToTagsMap[$0] ?? [])
            }
        }
        return clueToExtraHighlightMap
    }

    /**
     Extracts clue ids from a clue text, if any exist
        "17-, 49-, and 69-Across" -> ["17A","49A","69A"]
        "1- and 5-Down" -> ["1D","4D"]
        "12-, 14-Across" -> ["12A","14A"]
        "23-Down" -> ["23D"]
        "23 Down" -> ["23D"]
        "1 and 5 Across" -> ["1A" , "5A"]
     */
    private static func extractClueReferences(clue: String) -> [String] {
        let groupRegex = /\b(?<nums>(?:\d+\s*[\s-]\s*(?:,\s*)?(?:and\s+|&\s*)?)+)(?<dir>across|down)\b/
            .ignoresCase()

        var results: [String] = []
        for match in clue.matches(of: groupRegex) {
            let direction = match.dir.uppercased().first!
            let numbers = match.nums.matches(of: /\d+/).map { String($0.output) }
            for num in numbers {
                results.append("\(num)\(direction)")
            }
        }
        return results
    }
}

//
//  Sound.swift
//  friends-noise
//
//  Data model for sound entities
//

import Foundation
import SwiftUI

public struct Sound: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var name: String
    public var fileName: String
    public var isFavorite: Bool
    public let isBuiltIn: Bool
    public let createdAt: Date
    public var lastPlayedAt: Date?
    
    public init(
        id: UUID = UUID(),
        name: String,
        fileName: String,
        isFavorite: Bool = false,
        isBuiltIn: Bool = false,
        createdAt: Date = Date(),
        lastPlayedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.fileName = fileName
        self.isFavorite = isFavorite
        self.isBuiltIn = isBuiltIn
        self.createdAt = createdAt
        self.lastPlayedAt = lastPlayedAt
    }
    
    public var fileURL: URL? {
        if isBuiltIn {
            return Bundle.module.url(forResource: fileName, withExtension: "m4a")
        } else {
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            return documentsPath?.appendingPathComponent(fileName).appendingPathExtension("m4a")
        }
    }
}

// MARK: - Built-in Sounds Configuration

extension Sound {
    public static let builtInSounds: [(name: String, fileName: String)] = [
        ("Fart", "fart"),
        ("Laugh", "laugh"),
        ("Drum", "drum"),
        ("Fail Buzzer", "fail_buzzer"),
        ("Air Horn", "air_horn"),
        ("Applause", "applause"),
        ("Crickets", "crickets"),
        ("Rimshot", "rimshot"),
        ("Sad Trombone", "sad_trombone"),
        ("Victory", "victory")
    ]
    
    public var emoji: String {
        switch fileName {
        case "fart":        return "💨"
        case "laugh":       return "😂"
        case "drum":        return "🥁"
        case "fail_buzzer": return "❌"
        case "air_horn":    return "📯"
        case "applause":    return "👏"
        case "crickets":    return "🦗"
        case "rimshot":     return "🪘"
        case "sad_trombone": return "😢"
        case "victory":     return "🏆"
        default:            return "🎙️"
        }
    }
    
    public var cardColor: Color {
        switch fileName {
        case "fart":        return Color(.systemGreen).opacity(0.15)
        case "laugh":       return Color(.systemYellow).opacity(0.15)
        case "drum":        return Color(.systemOrange).opacity(0.15)
        case "fail_buzzer": return Color(.systemRed).opacity(0.15)
        case "air_horn":    return Color(.systemPurple).opacity(0.15)
        case "applause":    return Color(.systemBlue).opacity(0.15)
        case "crickets":    return Color(.systemMint).opacity(0.15)
        case "rimshot":     return Color(.systemBrown).opacity(0.15)
        case "sad_trombone": return Color(.systemIndigo).opacity(0.15)
        case "victory":     return Color(.systemYellow).opacity(0.2)
        default:            return Color(.secondarySystemBackground)
        }
    }
}

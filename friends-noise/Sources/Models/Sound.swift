//
//  Sound.swift
//  friends-noise
//
//  Data model for sound entities
//

import Foundation

/// Represents a sound in the soundboard
struct Sound: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var fileName: String
    var isFavorite: Bool
    let isBuiltIn: Bool
    let createdAt: Date
    var lastPlayedAt: Date?
    
    init(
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
    
    /// Computed property to get the full file URL for the sound
    var fileURL: URL? {
        if isBuiltIn {
            // .process() flattens the Sounds/ subdirectory into the bundle root
            return Bundle.module.url(forResource: fileName, withExtension: "m4a")
        } else {
            // User recordings are in Documents directory
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            return documentsPath?.appendingPathComponent(fileName).appendingPathExtension("m4a")
        }
    }
}

// MARK: - Built-in Sounds Configuration

extension Sound {
    /// Configuration for all built-in sounds
    static let builtInSounds: [(name: String, fileName: String)] = [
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
    
    var emoji: String {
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
    
    var cardColor: Color {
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

import SwiftUI

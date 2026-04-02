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
            // Built-in sounds are in the app bundle
            return Bundle.main.url(forResource: fileName, withExtension: "m4a", subdirectory: "Sounds")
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
}

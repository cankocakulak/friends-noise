//
//  SoundStore.swift
//  friends-noise
//
//  Manages sound data operations and initial import
//

import Foundation
import Combine

@MainActor
public class SoundStore: ObservableObject {
    /// Published array of all sounds
    @Published private(set) var sounds: [Sound] = []
    
    /// Key for storing sounds in UserDefaults
    private static let soundsKey = "soundStore.sounds"
    
    public init() {
        // Load existing sounds from persistence
        loadSounds()
        
        // Import built-in sounds on first launch
        importBuiltInSoundsIfNeeded()
    }
    
    // MARK: - Persistence
    
    private func loadSounds() {
        guard let data = UserDefaults.standard.data(forKey: Self.soundsKey) else {
            sounds = []
            return
        }
        
        do {
            let decoder = JSONDecoder()
            sounds = try decoder.decode([Sound].self, from: data)
        } catch {
            print("Failed to load sounds: \(error)")
            sounds = []
        }
    }
    
    private func saveSounds() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(sounds)
            UserDefaults.standard.set(data, forKey: Self.soundsKey)
        } catch {
            print("Failed to save sounds: \(error)")
        }
    }
    
    // MARK: - Built-in Sound Import
    
    /// Checks if built-in sounds need to be imported and performs the import
    private func importBuiltInSoundsIfNeeded() {
        let existingBuiltInFileNames = Set(sounds.filter(\.isBuiltIn).map(\.fileName))
        var changed = false
        
        for (name, fileName) in Sound.builtInSounds {
            guard !existingBuiltInFileNames.contains(fileName) else { continue }
            let sound = Sound(name: name, fileName: fileName, isBuiltIn: true)
            sounds.append(sound)
            changed = true
        }
        
        if changed {
            saveSounds()
        }
    }
    
    // MARK: - Queries
    
    /// Returns all sounds
    var allSounds: [Sound] {
        return sounds.sorted { $0.createdAt > $1.createdAt }
    }
    
    /// Returns only built-in sounds
    var builtInSounds: [Sound] {
        return sounds
            .filter { $0.isBuiltIn }
            .sorted { $0.name < $1.name }
    }
    
    /// Returns only user-recorded sounds
    var userSounds: [Sound] {
        return sounds
            .filter { !$0.isBuiltIn }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    /// Returns favorite sounds
    var favoriteSounds: [Sound] {
        return sounds
            .filter { $0.isFavorite }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    // MARK: - Mutations
    
    /// Adds a new user-recorded sound
    @discardableResult
    func addSound(name: String, fileName: String) -> Sound {
        let sound = Sound(
            name: name,
            fileName: fileName,
            isBuiltIn: false
        )
        sounds.insert(sound, at: 0) // Add to beginning for instant visibility
        saveSounds()
        return sound
    }
    
    /// Deletes a sound (only works for user-recorded sounds)
    func deleteSound(_ sound: Sound) throws {
        guard !sound.isBuiltIn else {
            throw SoundStoreError.cannotDeleteBuiltInSound
        }
        
        // Delete the file from disk if it exists
        if let fileURL = sound.fileURL {
            try? FileManager.default.removeItem(at: fileURL)
        }
        
        sounds.removeAll { $0.id == sound.id }
        saveSounds()
    }
    
    /// Toggles the favorite status of a sound
    func toggleFavorite(_ sound: Sound) {
        if let index = sounds.firstIndex(where: { $0.id == sound.id }) {
            sounds[index].isFavorite.toggle()
            saveSounds()
        }
    }
    
    /// Updates the last played timestamp
    func markAsPlayed(_ sound: Sound) {
        if let index = sounds.firstIndex(where: { $0.id == sound.id }) {
            sounds[index].lastPlayedAt = Date()
            saveSounds()
        }
    }
    
    /// Resets the store (for testing)
    func reset() {
        UserDefaults.standard.removeObject(forKey: Self.soundsKey)
        sounds = []
        importBuiltInSoundsIfNeeded()
    }
}

// MARK: - Errors

enum SoundStoreError: LocalizedError {
    case cannotDeleteBuiltInSound
    
    var errorDescription: String? {
        switch self {
        case .cannotDeleteBuiltInSound:
            return "Built-in sounds cannot be deleted"
        }
    }
}

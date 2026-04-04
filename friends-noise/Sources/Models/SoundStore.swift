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
    @Published private(set) var sounds: [Sound] = []
    
    private static let soundsKey = SharedConstants.soundsUserDefaultsKey
    
    private static var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: SharedConstants.appGroupID) ?? UserDefaults.standard
    }

    private static let screenshotSoundIDs: [UUID] = [
        UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
        UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
        UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
        UUID(uuidString: "55555555-5555-5555-5555-555555555555")!,
        UUID(uuidString: "66666666-6666-6666-6666-666666666666")!,
        UUID(uuidString: "77777777-7777-7777-7777-777777777777")!,
        UUID(uuidString: "88888888-8888-8888-8888-888888888888")!,
        UUID(uuidString: "99999999-9999-9999-9999-999999999999")!,
        UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!,
        UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!,
    ]
    
    public init() {
        if ProcessInfo.processInfo.environment[SharedConstants.screenshotModeEnvKey] == "1" {
            loadScreenshotSeed()
            return
        }

        migrateToSharedDefaultsIfNeeded()
        loadSounds()
        syncBuiltInSoundMetadata()
        importBuiltInSoundsIfNeeded()
    }
    
    // MARK: - Migration
    
    private func migrateToSharedDefaultsIfNeeded() {
        let migrationKey = "didMigrateToAppGroup"
        let shared = Self.sharedDefaults
        guard !shared.bool(forKey: migrationKey) else { return }
        
        if let data = UserDefaults.standard.data(forKey: Self.soundsKey) {
            shared.set(data, forKey: Self.soundsKey)
        }
        shared.set(true, forKey: migrationKey)
    }
    
    // MARK: - Persistence
    
    private func loadSounds() {
        guard let data = Self.sharedDefaults.data(forKey: Self.soundsKey) else {
            sounds = []
            return
        }
        
        do {
            sounds = try JSONDecoder().decode([Sound].self, from: data)
        } catch {
            print("Failed to load sounds: \(error)")
            sounds = []
        }
    }
    
    private func saveSounds() {
        do {
            let data = try JSONEncoder().encode(sounds)
            Self.sharedDefaults.set(data, forKey: Self.soundsKey)
        } catch {
            print("Failed to save sounds: \(error)")
        }
    }
    
    // MARK: - Built-in Sound Import
    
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

    private func syncBuiltInSoundMetadata() {
        var changed = false
        let namesByFileName = Dictionary(uniqueKeysWithValues: Sound.builtInSounds.map { ($0.fileName, $0.name) })

        for index in sounds.indices where sounds[index].isBuiltIn {
            guard let updatedName = namesByFileName[sounds[index].fileName] else { continue }
            guard sounds[index].name != updatedName else { continue }
            sounds[index].name = updatedName
            changed = true
        }

        if changed {
            saveSounds()
        }
    }
    
    // MARK: - Queries
    
    var allSounds: [Sound] {
        sounds.sorted { $0.createdAt > $1.createdAt }
    }
    
    var builtInSounds: [Sound] {
        sounds.filter(\.isBuiltIn).sorted { $0.name < $1.name }
    }
    
    var userSounds: [Sound] {
        sounds.filter { !$0.isBuiltIn }.sorted { $0.createdAt > $1.createdAt }
    }
    
    var favoriteSounds: [Sound] {
        sounds.filter(\.isFavorite).sorted { $0.createdAt > $1.createdAt }
    }
    
    // MARK: - Mutations
    
    @discardableResult
    func addSound(name: String, fileName: String) -> Sound {
        let sound = Sound(name: name, fileName: fileName, isBuiltIn: false)
        sounds.insert(sound, at: 0)
        saveSounds()
        return sound
    }
    
    func deleteSound(_ sound: Sound) {
        if !sound.isBuiltIn, let fileURL = sound.fileURL {
            try? FileManager.default.removeItem(at: fileURL)
        }
        sounds.removeAll { $0.id == sound.id }
        saveSounds()
    }
    
    func renameSound(_ sound: Sound, newName: String) {
        if let index = sounds.firstIndex(where: { $0.id == sound.id }) {
            sounds[index].name = newName
            saveSounds()
        }
    }
    
    func toggleFavorite(_ sound: Sound) {
        if let index = sounds.firstIndex(where: { $0.id == sound.id }) {
            sounds[index].isFavorite.toggle()
            saveSounds()
        }
    }
    
    func markAsPlayed(_ sound: Sound) {
        if let index = sounds.firstIndex(where: { $0.id == sound.id }) {
            sounds[index].lastPlayedAt = Date()
            saveSounds()
        }
    }
    
    func restoreDefaultSounds() {
        importBuiltInSoundsIfNeeded()
    }
    
    func reset() {
        Self.sharedDefaults.removeObject(forKey: Self.soundsKey)
        sounds = []
        importBuiltInSoundsIfNeeded()
    }

    private func loadScreenshotSeed() {
        let now = Date()
        let entries: [(UUID, String, String, Bool, Bool, TimeInterval, TimeInterval?)] = [
            (Self.screenshotSoundIDs[0], "Inside Joke", "recording_screenshot", true, false, 10, 30),
            (Self.screenshotSoundIDs[1], "Victory", "victory", true, true, 20, 60),
            (Self.screenshotSoundIDs[2], "Trombone", "sad_trombone", false, true, 30, 120),
            (Self.screenshotSoundIDs[3], "No No No", "rimshot", false, true, 40, 180),
            (Self.screenshotSoundIDs[4], "Gasp", "crickets", false, true, 50, 240),
            (Self.screenshotSoundIDs[5], "Applause", "applause", true, true, 60, 300),
            (Self.screenshotSoundIDs[6], "Cheer", "air_horn", true, true, 70, 360),
            (Self.screenshotSoundIDs[7], "Fail", "fail_buzzer", false, true, 80, 420),
            (Self.screenshotSoundIDs[8], "Whoosh", "drum", false, true, 90, nil),
            (Self.screenshotSoundIDs[9], "Crowd Laugh", "laugh", true, true, 100, nil),
            (Self.screenshotSoundIDs[10], "Giggle", "fart", false, true, 110, nil),
        ]

        sounds = entries.map { id, name, fileName, isFavorite, isBuiltIn, createdAgo, playedAgo in
            Sound(
                id: id,
                name: name,
                fileName: fileName,
                isFavorite: isFavorite,
                isBuiltIn: isBuiltIn,
                createdAt: now.addingTimeInterval(-createdAgo),
                lastPlayedAt: playedAgo.map { now.addingTimeInterval(-$0) }
            )
        }

        if let data = try? JSONEncoder().encode(sounds) {
            Self.sharedDefaults.set(data, forKey: Self.soundsKey)
        }
    }
}

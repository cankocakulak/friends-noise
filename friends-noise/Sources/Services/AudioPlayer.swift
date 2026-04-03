//
//  AudioPlayer.swift
//  friends-noise
//
//  Audio playback with low latency and active state management
//

import Foundation
import AVFoundation
import Combine

/// Errors that can occur during audio playback
enum AudioPlayerError: LocalizedError {
    case fileNotFound
    case invalidFile
    case playbackFailed(Error)
    case audioSessionError(Error)
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "Ses dosyası bulunamadı"
        case .invalidFile:
            return "Ses dosyası bozuk"
        case .playbackFailed(let error):
            return "Oynatma hatası: \(error.localizedDescription)"
        case .audioSessionError(let error):
            return "Ses oturumu hatası: \(error.localizedDescription)"
        }
    }
}

/// Manages audio playback with low latency
@MainActor
class AudioPlayer: NSObject, ObservableObject {
    // MARK: - Published Properties
    
    /// ID of the currently playing sound, nil if not playing
    @Published private(set) var currentlyPlayingSoundId: UUID?
    
    /// Current playback state
    @Published private(set) var isPlaying = false
    
    /// Error state
    @Published private(set) var error: AudioPlayerError?
    
    // MARK: - Private Properties
    
    /// The AVAudioPlayer instance
    private var player: AVAudioPlayer?
    
    /// Preloaded sounds for low latency
    private var preloadedPlayers: [UUID: AVAudioPlayer] = [:]
    
    /// Cancellables for Combine
    private var cancellables = Set<AnyCancellable>()
    
    /// Audio session
    private let audioSession = AVAudioSession.sharedInstance()
    
    // MARK: - Initialization
    
    override init() {
        super.init()
        setupAudioSession()
        setupNotifications()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setupAudioSession() {
        do {
            // Configure for playback, even in silent mode
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func setupNotifications() {
        // Handle audio session interruptions
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioSessionInterruption),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
        
        // Handle route changes (e.g., headphones connected/disconnected)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
    }
    
    @objc private func handleAudioSessionInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            // Playback was interrupted
            stop()
        case .ended:
            // Interruption ended - could optionally resume here
            break
        @unknown default:
            break
        }
    }
    
    @objc private func handleRouteChange(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }
        
        switch reason {
        case .oldDeviceUnavailable:
            // Headphones unplugged - stop playback
            stop()
        default:
            break
        }
    }
    
    // MARK: - Playback Control
    
    /// Plays a sound
    /// - Parameters:
    ///   - sound: The sound to play
    ///   - store: The SoundStore to update last played timestamp
    func play(sound: Sound, store: SoundStore) {
        if currentlyPlayingSoundId != nil {
            stop()
        }
        
        guard let fileURL = sound.fileURL else {
            print("[AudioPlayer] ERROR: fileURL is nil for '\(sound.fileName)' (isBuiltIn: \(sound.isBuiltIn))")
            error = .fileNotFound
            showToast("Ses çalınamadı")
            return
        }
        
        let exists = FileManager.default.fileExists(atPath: fileURL.path)
        let size = (try? FileManager.default.attributesOfItem(atPath: fileURL.path)[.size] as? Int) ?? -1
        print("[AudioPlayer] Playing '\(sound.name)' url=\(fileURL.lastPathComponent) exists=\(exists) size=\(size)")
        
        guard exists, size > 0 else {
            print("[AudioPlayer] ERROR: file missing or empty")
            error = .fileNotFound
            showToast("Ses dosyası bulunamadı")
            return
        }
        
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
            
            let newPlayer = try AVAudioPlayer(contentsOf: fileURL)
            newPlayer.delegate = self
            newPlayer.prepareToPlay()
            newPlayer.volume = 1.0
            
            guard newPlayer.play() else {
                print("[AudioPlayer] ERROR: play() returned false")
                error = .playbackFailed(NSError(domain: "AudioPlayer", code: -1))
                showToast("Ses çalınamadı")
                return
            }
            
            print("[AudioPlayer] OK: playing duration=\(newPlayer.duration)s")
            
            self.player = newPlayer
            self.currentlyPlayingSoundId = sound.id
            self.isPlaying = true
            self.error = nil
            
            store.markAsPlayed(sound)
            RecentSoundsManager.shared.addSound(sound)
            
        } catch {
            print("[AudioPlayer] ERROR: \(error)")
            self.error = .playbackFailed(error)
            showToast("Ses çalınamadı")
        }
    }
    
    /// Stops the current playback
    func stop() {
        player?.stop()
        player = nil
        currentlyPlayingSoundId = nil
        isPlaying = false
    }
    
    /// Preloads a sound for low-latency playback
    /// - Parameter sound: The sound to preload
    func preload(sound: Sound) {
        guard let fileURL = sound.fileURL else { return }
        
        do {
            let preloadedPlayer = try AVAudioPlayer(contentsOf: fileURL)
            preloadedPlayer.prepareToPlay()
            preloadedPlayers[sound.id] = preloadedPlayer
        } catch {
            print("Failed to preload sound: \(error)")
        }
    }
    
    // MARK: - Toast
    
    private func showToast(_ message: String) {
        // Post notification for toast display
        NotificationCenter.default.post(
            name: .showToast,
            object: nil,
            userInfo: ["message": message]
        )
    }
}

// MARK: - AVAudioPlayerDelegate

extension AudioPlayer: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            self.player = nil
            self.currentlyPlayingSoundId = nil
            self.isPlaying = false
        }
    }
    
    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in
            self.error = .invalidFile
            self.player = nil
            self.currentlyPlayingSoundId = nil
            self.isPlaying = false
            showToast("Ses çalınamadı")
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let showToast = Notification.Name("showToast")
}

// MARK: - Recent Sounds Manager

/// Manages the list of recently played sounds
@MainActor
class RecentSoundsManager: ObservableObject {
    static let shared = RecentSoundsManager()
    
    /// Published array of recent sound IDs (stored for persistence)
    @Published private(set) var recentSoundIDs: [UUID] = []
    
    private static let maxCount = 10
    private static let storageKey = "recentSounds"
    
    init() {
        loadRecentSounds()
    }
    
    /// Adds a sound to the recent list
    func addSound(_ sound: Sound) {
        // Remove if already exists (to move to top)
        recentSoundIDs.removeAll { $0 == sound.id }
        
        // Add to beginning
        recentSoundIDs.insert(sound.id, at: 0)
        
        // Trim to max count
        if recentSoundIDs.count > Self.maxCount {
            recentSoundIDs = Array(recentSoundIDs.prefix(Self.maxCount))
        }
        
        saveRecentSounds()
    }
    
    /// Returns the recent sounds resolved against the provided sound store
    func resolvedSounds(from store: SoundStore) -> [Sound] {
        let allSounds = store.allSounds
        return recentSoundIDs.compactMap { id in
            allSounds.first { $0.id == id }
        }
    }
    
    /// Returns the count of recent sounds
    var count: Int {
        return recentSoundIDs.count
    }
    
    /// Checks if there are any recent sounds
    var isEmpty: Bool {
        return recentSoundIDs.isEmpty
    }
    
    /// Clears the recent sounds list
    func clear() {
        recentSoundIDs.removeAll()
        UserDefaults.standard.removeObject(forKey: Self.storageKey)
    }
    
    // MARK: - Persistence
    
    private func loadRecentSounds() {
        // Load sound IDs from UserDefaults
        guard let data = UserDefaults.standard.data(forKey: Self.storageKey),
              let ids = try? JSONDecoder().decode([UUID].self, from: data) else {
            recentSoundIDs = []
            return
        }
        
        recentSoundIDs = ids
    }
    
    private func saveRecentSounds() {
        if let data = try? JSONEncoder().encode(recentSoundIDs) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }
}

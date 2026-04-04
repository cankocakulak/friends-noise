//
//  AudioPlayer.swift
//  friends-noise
//
//  Audio playback with low latency and active state management
//

import Foundation
import AVFoundation
import Combine

enum AudioPlayerError: LocalizedError {
    case fileNotFound
    case invalidFile
    case playbackFailed(Error)
    case audioSessionError(Error)
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "Sound file not found"
        case .invalidFile:
            return "Sound file is corrupted"
        case .playbackFailed(let error):
            return "Playback error: \(error.localizedDescription)"
        case .audioSessionError(let error):
            return "Audio session error: \(error.localizedDescription)"
        }
    }
}

@MainActor
class AudioPlayer: NSObject, ObservableObject {
    @Published private(set) var currentlyPlayingSoundId: UUID?
    @Published private(set) var isPlaying = false
    @Published private(set) var error: AudioPlayerError?
    
    private var player: AVAudioPlayer?
    private var preloadedPlayers: [UUID: AVAudioPlayer] = [:]
    private var cancellables = Set<AnyCancellable>()
    private let audioSession = AVAudioSession.sharedInstance()
    
    override init() {
        super.init()
        setupAudioSession()
        setupNotifications()
        configureScreenshotScenarioIfNeeded()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupAudioSession() {
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioSessionInterruption),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
    }

    private func configureScreenshotScenarioIfNeeded() {
        guard ProcessInfo.processInfo.environment[SharedConstants.screenshotModeEnvKey] == "1" else {
            return
        }

        guard ProcessInfo.processInfo.environment[SharedConstants.screenshotScenarioEnvKey]?.lowercased() == "playback" else {
            return
        }

        currentlyPlayingSoundId = UUID(uuidString: "11111111-1111-1111-1111-111111111111")
        isPlaying = true
    }
    
    @objc private func handleAudioSessionInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            stop()
        case .ended:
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
            stop()
        default:
            break
        }
    }
    
    func play(sound: Sound, store: SoundStore) {
        if currentlyPlayingSoundId != nil {
            stop()
        }
        
        guard let fileURL = sound.fileURL else {
            print("[AudioPlayer] ERROR: fileURL is nil for '\(sound.fileName)' (isBuiltIn: \(sound.isBuiltIn))")
            error = .fileNotFound
            showToast("Cannot play sound")
            return
        }
        
        let exists = FileManager.default.fileExists(atPath: fileURL.path)
        let size = (try? FileManager.default.attributesOfItem(atPath: fileURL.path)[.size] as? Int) ?? -1
        print("[AudioPlayer] Playing '\(sound.name)' url=\(fileURL.lastPathComponent) exists=\(exists) size=\(size)")
        
        guard exists, size > 0 else {
            print("[AudioPlayer] ERROR: file missing or empty")
            error = .fileNotFound
            showToast("Sound file not found")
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
                showToast("Cannot play sound")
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
            showToast("Cannot play sound")
        }
    }
    
    func stop() {
        player?.stop()
        player = nil
        currentlyPlayingSoundId = nil
        isPlaying = false
    }
    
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
    
    private func showToast(_ message: String) {
        NotificationCenter.default.post(
            name: .showToast,
            object: nil,
            userInfo: ["message": message]
        )
    }
}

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
            showToast("Cannot play sound")
        }
    }
}

extension Notification.Name {
    static let showToast = Notification.Name("showToast")
}

@MainActor
class RecentSoundsManager: ObservableObject {
    static let shared = RecentSoundsManager()
    
    @Published private(set) var recentSoundIDs: [UUID] = []
    
    private static let maxCount = 10
    private static let storageKey = "recentSounds"
    private static let screenshotRecentIDs: [UUID] = [
        UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        UUID(uuidString: "66666666-6666-6666-6666-666666666666")!,
        UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
        UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
    ]
    
    init() {
        if ProcessInfo.processInfo.environment[SharedConstants.screenshotModeEnvKey] == "1" {
            recentSoundIDs = Self.screenshotRecentIDs
            saveRecentSounds()
            return
        }
        loadRecentSounds()
    }
    
    func addSound(_ sound: Sound) {
        recentSoundIDs.removeAll { $0 == sound.id }
        recentSoundIDs.insert(sound.id, at: 0)
        
        if recentSoundIDs.count > Self.maxCount {
            recentSoundIDs = Array(recentSoundIDs.prefix(Self.maxCount))
        }
        
        saveRecentSounds()
    }
    
    func resolvedSounds(from store: SoundStore) -> [Sound] {
        let allSounds = store.allSounds
        return recentSoundIDs.compactMap { id in
            allSounds.first { $0.id == id }
        }
    }
    
    var count: Int { recentSoundIDs.count }
    var isEmpty: Bool { recentSoundIDs.isEmpty }
    
    func clear() {
        recentSoundIDs.removeAll()
        UserDefaults.standard.removeObject(forKey: Self.storageKey)
    }
    
    private func loadRecentSounds() {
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

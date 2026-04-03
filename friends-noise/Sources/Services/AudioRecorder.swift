//
//  AudioRecorder.swift
//  friends-noise
//
//  Audio recording infrastructure with permission management
//

import Foundation
import AVFoundation
import Combine

/// Errors that can occur during audio recording
enum AudioRecorderError: LocalizedError {
    case permissionDenied
    case permissionRestricted
    case insufficientStorage
    case recordingInProgress
    case noRecordingInProgress
    case recordingTooShort
    case invalidConfiguration
    case fileSystemError(Error)
    case audioSessionError(Error)
    case recorderError(Error)
    
    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Mikrofon izni reddedildi. Ayarlar'dan izin vermeniz gerekiyor."
        case .permissionRestricted:
            return "Mikrofon izni kısıtlanmış. Ebeveyn kontrollerini kontrol edin."
        case .insufficientStorage:
            return "Yetersiz depolama alanı. Kayıt başlatılamıyor."
        case .recordingInProgress:
            return "Zaten bir kayıt devam ediyor."
        case .noRecordingInProgress:
            return "Devam eden bir kayıt yok."
        case .recordingTooShort:
            return "Çok kısa kayıt. En az 0.5 saniye kaydetmelisiniz."
        case .invalidConfiguration:
            return "Ses kayıt yapılandırması geçersiz."
        case .fileSystemError(let error):
            return "Dosya sistemi hatası: \(error.localizedDescription)"
        case .audioSessionError(let error):
            return "Ses oturumu hatası: \(error.localizedDescription)"
        case .recorderError(let error):
            return "Kayıt hatası: \(error.localizedDescription)"
        }
    }
}

/// Represents the current state of the audio recorder
enum RecordingState: Equatable {
    case idle
    case requestingPermission
    case preparing
    case recording(startTime: Date)
    case stopping
    case processing
    case error(AudioRecorderError)
    
    static func == (lhs: RecordingState, rhs: RecordingState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle),
             (.requestingPermission, .requestingPermission),
             (.preparing, .preparing),
             (.stopping, .stopping),
             (.processing, .processing):
            return true
        case (.recording(let lhsTime), .recording(let rhsTime)):
            return lhsTime == rhsTime
        case (.error(let lhsError), .error(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        default:
            return false
        }
    }
    
    var isRecording: Bool {
        if case .recording = self { return true }
        return false
    }
    
    var canStartRecording: Bool {
        switch self {
        case .idle, .error:
            return true
        default:
            return false
        }
    }
}

/// Manages audio recording functionality
@MainActor
class AudioRecorder: NSObject, ObservableObject {
    // MARK: - Published Properties
    
    /// Current recording state
    @Published private(set) var state: RecordingState = .idle
    
    /// Current recording duration in seconds
    @Published private(set) var currentDuration: TimeInterval = 0
    
    /// Recording progress (0.0 to 1.0, where 1.0 is maxDuration)
    @Published private(set) var progress: Double = 0
    
    // MARK: - Constants
    
    /// Maximum recording duration in seconds
    static let maxDuration: TimeInterval = 30
    
    /// Minimum recording duration in seconds (recordings shorter than this are discarded)
    static let minDuration: TimeInterval = 0.5
    
    /// Audio format settings
    private let audioSettings: [String: Any] = [
        AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
        AVSampleRateKey: 44100,
        AVNumberOfChannelsKey: 1,
        AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]
    
    // MARK: - Private Properties
    
    /// The AVAudioRecorder instance
    private var recorder: AVAudioRecorder?
    
    /// Main-run-loop timer subscription (unsafe: cancel from deinit)
    private nonisolated(unsafe) var durationCancellable: AnyCancellable?
    
    /// The URL of the current recording
    private var currentRecordingURL: URL?
    
    /// Cancellables for Combine
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    override init() {
        super.init()
        setupNotifications()
    }
    
    deinit {
        durationCancellable?.cancel()
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setupNotifications() {
        // Handle audio session interruptions
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioSessionInterruption),
            name: AVAudioSession.interruptionNotification,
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
            // Recording was interrupted (e.g., phone call)
            Task { @MainActor in
                _ = try? await stopRecording()
            }
        case .ended:
            // Interruption ended - could optionally resume here
            break
        @unknown default:
            break
        }
    }
    
    // MARK: - Permission Management
    
    /// Checks the current microphone permission status
    func checkPermission() -> AVAudioSession.RecordPermission {
        return AVAudioSession.sharedInstance().recordPermission
    }
    
    /// Requests microphone permission from the user
    /// - Returns: True if permission was granted, false otherwise
    func requestPermission() async -> Bool {
        let session = AVAudioSession.sharedInstance()
        
        switch session.recordPermission {
        case .granted:
            return true
        case .denied:
            return false
        case .undetermined:
            state = .requestingPermission
            let granted = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
                session.requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            }
            state = .idle
            return granted
        @unknown default:
            return false
        }
    }
    
    /// Ensures permission is granted before proceeding
    /// - Throws: AudioRecorderError if permission is denied or restricted
    private func ensurePermission() async throws {
        let permission = checkPermission()
        
        switch permission {
        case .granted:
            return
        case .denied:
            throw AudioRecorderError.permissionDenied
        case .undetermined:
            let granted = await requestPermission()
            if !granted {
                throw AudioRecorderError.permissionDenied
            }
        @unknown default:
            throw AudioRecorderError.permissionDenied
        }
    }
    
    // MARK: - Storage Management
    
    /// Checks if there's sufficient storage space for recording
    /// - Parameter requiredBytes: Minimum bytes required (default: 5MB)
    /// - Returns: True if sufficient space exists
    private func hasSufficientStorage(requiredBytes: UInt64 = 5 * 1024 * 1024) -> Bool {
        do {
            let fileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let values = try fileURL.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            if let availableCapacity = values.volumeAvailableCapacityForImportantUsage {
                return availableCapacity >= Int64(requiredBytes)
            }
        } catch {
            print("Failed to check storage: \(error)")
        }
        return true // Assume sufficient if we can't check
    }
    
    /// Generates a unique filename for the recording
    private func generateRecordingFileName() -> String {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        return "recording_\(timestamp)"
    }
    
    /// Gets the URL for a new recording file
    private func getRecordingURL(for fileName: String) -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsPath.appendingPathComponent(fileName).appendingPathExtension("m4a")
    }
    
    // MARK: - Recording Control
    
    /// Starts a new audio recording
    /// - Throws: AudioRecorderError if recording cannot start
    func startRecording() async throws {
        // Check if already recording
        guard state.canStartRecording else {
            if case .recording = state {
                throw AudioRecorderError.recordingInProgress
            }
            return
        }
        
        // Check permission
        try await ensurePermission()
        
        // Check storage
        guard hasSufficientStorage() else {
            state = .error(.insufficientStorage)
            throw AudioRecorderError.insufficientStorage
        }
        
        state = .preparing
        
        do {
            // Configure audio session
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            
            // Create recording file URL
            let fileName = generateRecordingFileName()
            let fileURL = getRecordingURL(for: fileName)
            currentRecordingURL = fileURL
            
            // Create and configure recorder
            let newRecorder = try AVAudioRecorder(url: fileURL, settings: audioSettings)
            newRecorder.delegate = self
            newRecorder.isMeteringEnabled = true
            
            guard newRecorder.prepareToRecord() else {
                throw AudioRecorderError.invalidConfiguration
            }
            
            self.recorder = newRecorder
            
            // Start recording
            guard newRecorder.record() else {
                throw AudioRecorderError.recorderError(NSError(domain: "AudioRecorder", code: -1))
            }
            
            let startTime = Date()
            state = .recording(startTime: startTime)
            
            // Start duration timer
            startDurationTimer()
            
            // Set up auto-stop at max duration
            Task {
                try? await Task.sleep(nanoseconds: UInt64(Self.maxDuration * 1_000_000_000))
                if state.isRecording {
                    _ = try? await stopRecording()
                }
            }
            
        } catch let error as AudioRecorderError {
            state = .error(error)
            throw error
        } catch {
            let recorderError = AudioRecorderError.recorderError(error)
            state = .error(recorderError)
            throw recorderError
        }
    }
    
    /// Stops the current recording
    /// - Returns: The URL of the recorded file if successful
    /// - Throws: AudioRecorderError if no recording is in progress
    func stopRecording() async throws -> URL? {
        guard case .recording = state else {
            throw AudioRecorderError.noRecordingInProgress
        }
        
        state = .stopping
        stopDurationTimer()
        
        guard let recorder = recorder, let fileURL = currentRecordingURL else {
            state = .error(.noRecordingInProgress)
            throw AudioRecorderError.noRecordingInProgress
        }
        
        // Capture duration BEFORE stopping (stop resets currentTime to 0)
        let duration = recorder.currentTime
        
        recorder.stop()
        
        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            print("Failed to deactivate audio session: \(error)")
        }
        
        print("[AudioRecorder] stopped, duration=\(duration)s")
        
        guard duration >= Self.minDuration else {
            // Delete the file if too short
            try? FileManager.default.removeItem(at: fileURL)
            state = .error(.recordingTooShort)
            self.recorder = nil
            self.currentRecordingURL = nil
            throw AudioRecorderError.recordingTooShort
        }
        
        state = .processing
        
        // Small delay to ensure file is written
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        state = .idle
        self.recorder = nil
        self.currentRecordingURL = nil
        currentDuration = 0
        progress = 0
        
        return fileURL
    }
    
    /// Cancels the current recording without saving
    func cancelRecording() {
        guard state.isRecording else { return }
        
        stopDurationTimer()
        recorder?.stop()
        
        // Delete the partial recording
        if let fileURL = currentRecordingURL {
            try? FileManager.default.removeItem(at: fileURL)
        }
        
        // Deactivate audio session
        try? AVAudioSession.sharedInstance().setActive(false)
        
        recorder = nil
        currentRecordingURL = nil
        currentDuration = 0
        progress = 0
        state = .idle
    }
    
    // MARK: - Timer Management
    
    private func startDurationTimer() {
        durationCancellable?.cancel()
        durationCancellable = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateDuration()
            }
    }
    
    private func stopDurationTimer() {
        durationCancellable?.cancel()
        durationCancellable = nil
    }
    
    private func updateDuration() {
        guard case .recording(let startTime) = state else { return }
        
        currentDuration = Date().timeIntervalSince(startTime)
        progress = min(currentDuration / Self.maxDuration, 1.0)
        
        // Auto-stop if max duration reached
        if currentDuration >= Self.maxDuration {
            Task {
                _ = try? await stopRecording()
            }
        }
    }
    
    // MARK: - Formatting
    
    /// Formats duration as MM:SS string
    static func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    /// Current formatted duration string
    var formattedDuration: String {
        return Self.formatDuration(currentDuration)
    }
}

// MARK: - AVAudioRecorderDelegate

extension AudioRecorder: AVAudioRecorderDelegate {
    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            Task { @MainActor in
                self.state = .error(.recorderError(NSError(domain: "AudioRecorder", code: -2, userInfo: [NSLocalizedDescriptionKey: "Recording finished unsuccessfully"])))
            }
        }
    }
    
    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error = error {
            Task { @MainActor in
                self.state = .error(.recorderError(error))
            }
        }
    }
}

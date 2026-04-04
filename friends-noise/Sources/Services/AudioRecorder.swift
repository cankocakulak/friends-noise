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
            return "Microphone access denied. Please enable it in Settings."
        case .permissionRestricted:
            return "Microphone access is restricted. Check parental controls."
        case .insufficientStorage:
            return "Not enough storage space to start recording."
        case .recordingInProgress:
            return "A recording is already in progress."
        case .noRecordingInProgress:
            return "No recording in progress."
        case .recordingTooShort:
            return "Recording too short. Record at least 0.5 seconds."
        case .invalidConfiguration:
            return "Invalid audio recording configuration."
        case .fileSystemError(let error):
            return "File system error: \(error.localizedDescription)"
        case .audioSessionError(let error):
            return "Audio session error: \(error.localizedDescription)"
        case .recorderError(let error):
            return "Recording error: \(error.localizedDescription)"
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

@MainActor
class AudioRecorder: NSObject, ObservableObject {
    @Published private(set) var state: RecordingState = .idle
    @Published private(set) var currentDuration: TimeInterval = 0
    @Published private(set) var progress: Double = 0
    
    static let maxDuration: TimeInterval = 30
    static let minDuration: TimeInterval = 0.5
    
    private let audioSettings: [String: Any] = [
        AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
        AVSampleRateKey: 44100,
        AVNumberOfChannelsKey: 1,
        AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]
    
    private var recorder: AVAudioRecorder?
    private nonisolated(unsafe) var durationCancellable: AnyCancellable?
    private var currentRecordingURL: URL?
    private var cancellables = Set<AnyCancellable>()
    
    override init() {
        super.init()
        setupNotifications()
        configureScreenshotScenarioIfNeeded()
    }
    
    deinit {
        durationCancellable?.cancel()
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioSessionInterruption),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )
    }

    private func configureScreenshotScenarioIfNeeded() {
        guard ProcessInfo.processInfo.environment[SharedConstants.screenshotModeEnvKey] == "1" else {
            return
        }

        guard ProcessInfo.processInfo.environment[SharedConstants.screenshotScenarioEnvKey]?.lowercased() == "recording" else {
            return
        }

        let simulatedDuration: TimeInterval = 12
        currentDuration = simulatedDuration
        progress = simulatedDuration / Self.maxDuration
        state = .recording(startTime: Date().addingTimeInterval(-simulatedDuration))
    }
    
    @objc private func handleAudioSessionInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            Task { @MainActor in
                _ = try? await stopRecording()
            }
        case .ended:
            break
        @unknown default:
            break
        }
    }
    
    func checkPermission() -> AVAudioSession.RecordPermission {
        return AVAudioSession.sharedInstance().recordPermission
    }
    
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
        return true
    }
    
    private func generateRecordingFileName() -> String {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        return "recording_\(timestamp)"
    }
    
    private func getRecordingURL(for fileName: String) -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsPath.appendingPathComponent(fileName).appendingPathExtension("m4a")
    }
    
    func startRecording() async throws {
        guard state.canStartRecording else {
            if case .recording = state {
                throw AudioRecorderError.recordingInProgress
            }
            return
        }
        
        try await ensurePermission()
        
        guard hasSufficientStorage() else {
            state = .error(.insufficientStorage)
            throw AudioRecorderError.insufficientStorage
        }
        
        state = .preparing
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            
            let fileName = generateRecordingFileName()
            let fileURL = getRecordingURL(for: fileName)
            currentRecordingURL = fileURL
            
            let newRecorder = try AVAudioRecorder(url: fileURL, settings: audioSettings)
            newRecorder.delegate = self
            newRecorder.isMeteringEnabled = true
            
            guard newRecorder.prepareToRecord() else {
                throw AudioRecorderError.invalidConfiguration
            }
            
            self.recorder = newRecorder
            
            guard newRecorder.record() else {
                throw AudioRecorderError.recorderError(NSError(domain: "AudioRecorder", code: -1))
            }
            
            let startTime = Date()
            state = .recording(startTime: startTime)
            startDurationTimer()
            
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
        
        let duration = recorder.currentTime
        recorder.stop()
        
        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            print("Failed to deactivate audio session: \(error)")
        }
        
        print("[AudioRecorder] stopped, duration=\(duration)s")
        
        guard duration >= Self.minDuration else {
            try? FileManager.default.removeItem(at: fileURL)
            state = .error(.recordingTooShort)
            self.recorder = nil
            self.currentRecordingURL = nil
            throw AudioRecorderError.recordingTooShort
        }
        
        state = .processing
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        state = .idle
        self.recorder = nil
        self.currentRecordingURL = nil
        currentDuration = 0
        progress = 0
        
        return fileURL
    }
    
    func cancelRecording() {
        guard state.isRecording else { return }
        
        stopDurationTimer()
        recorder?.stop()
        
        if let fileURL = currentRecordingURL {
            try? FileManager.default.removeItem(at: fileURL)
        }
        
        try? AVAudioSession.sharedInstance().setActive(false)
        
        recorder = nil
        currentRecordingURL = nil
        currentDuration = 0
        progress = 0
        state = .idle
    }
    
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
        
        if currentDuration >= Self.maxDuration {
            Task {
                _ = try? await stopRecording()
            }
        }
    }
    
    static func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var formattedDuration: String {
        return Self.formatDuration(currentDuration)
    }
}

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

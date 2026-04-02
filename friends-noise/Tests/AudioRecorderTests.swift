//
//  AudioRecorderTests.swift
//  friends-noise
//
//  Unit tests for AudioRecorder functionality
//

import XCTest
@testable import friends_noise

@MainActor
final class AudioRecorderTests: XCTestCase {
    
    var audioRecorder: AudioRecorder!
    
    override func setUp() {
        super.setUp()
        audioRecorder = AudioRecorder()
    }
    
    override func tearDown() {
        audioRecorder.cancelRecording()
        audioRecorder = nil
        super.tearDown()
    }
    
    // MARK: - Permission Tests
    
    func testPermissionCheckReturnsValidStatus() {
        let permission = audioRecorder.checkPermission()
        // Permission should be one of the valid states
        XCTAssertTrue(
            permission == .granted || permission == .denied || permission == .undetermined,
            "Permission should be a valid AVAudioSession.RecordPermission"
        )
    }
    
    func testRequestPermissionDoesNotCrash() async {
        // This test verifies the permission request method doesn't crash
        // The actual result depends on the test environment
        _ = await audioRecorder.requestPermission()
        // Test passes if we reach here without crashing
        XCTAssertTrue(true)
    }
    
    // MARK: - State Tests
    
    func testInitialStateIsIdle() {
        XCTAssertEqual(audioRecorder.state, .idle)
    }
    
    func testStateCanStartRecordingWhenIdle() {
        XCTAssertTrue(audioRecorder.state.canStartRecording)
    }
    
    func testFormattedDurationReturnsCorrectFormat() {
        // Test the static formatter
        XCTAssertEqual(AudioRecorder.formatDuration(0), "00:00")
        XCTAssertEqual(AudioRecorder.formatDuration(5), "00:05")
        XCTAssertEqual(AudioRecorder.formatDuration(30), "00:30")
        XCTAssertEqual(AudioRecorder.formatDuration(61), "01:01")
        XCTAssertEqual(AudioRecorder.formatDuration(125), "02:05")
    }
    
    // MARK: - Constants Tests
    
    func testMaxDurationIs30Seconds() {
        XCTAssertEqual(AudioRecorder.maxDuration, 30)
    }
    
    func testMinDurationIsHalfSecond() {
        XCTAssertEqual(AudioRecorder.minDuration, 0.5)
    }
    
    // MARK: - Error Tests
    
    func testAudioRecorderErrorLocalizedDescriptions() {
        let errors: [AudioRecorderError] = [
            .permissionDenied,
            .permissionRestricted,
            .insufficientStorage,
            .recordingInProgress,
            .noRecordingInProgress,
            .recordingTooShort,
            .invalidConfiguration
        ]
        
        for error in errors {
            XCTAssertNotNil(error.errorDescription)
            XCTAssertFalse(error.errorDescription?.isEmpty ?? true)
        }
    }
    
    func testRecordingStateEquality() {
        let state1 = RecordingState.idle
        let state2 = RecordingState.idle
        XCTAssertEqual(state1, state2)
        
        let state3 = RecordingState.recording(startTime: Date(timeIntervalSince1970: 1000))
        let state4 = RecordingState.recording(startTime: Date(timeIntervalSince1970: 1000))
        XCTAssertEqual(state3, state4)
        
        let state5 = RecordingState.recording(startTime: Date(timeIntervalSince1970: 1000))
        let state6 = RecordingState.recording(startTime: Date(timeIntervalSince1970: 2000))
        XCTAssertNotEqual(state5, state6)
    }
    
    func testRecordingStateIsRecording() {
        XCTAssertFalse(RecordingState.idle.isRecording)
        XCTAssertFalse(RecordingState.preparing.isRecording)
        XCTAssertTrue(RecordingState.recording(startTime: Date()).isRecording)
        XCTAssertFalse(RecordingState.stopping.isRecording)
    }
    
    // MARK: - Recording Control Tests (without actual recording)
    
    func testCancelRecordingWhenIdleDoesNotCrash() {
        // Should not crash when called in idle state
        audioRecorder.cancelRecording()
        XCTAssertEqual(audioRecorder.state, .idle)
    }
    
    // MARK: - Storage Tests
    
    func testDocumentsDirectoryIsAccessible() {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        XCTAssertNotNil(documentsPath)
        
        var isDirectory: ObjCBool = false
        let exists = FileManager.default.fileExists(atPath: documentsPath!.path, isDirectory: &isDirectory)
        XCTAssertTrue(exists)
        XCTAssertTrue(isDirectory.boolValue)
    }
}

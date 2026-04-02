//
//  RecordingOverlayView.swift
//  friends-noise
//
//  Full-screen recording overlay UI with animations
//

import SwiftUI

/// Full-screen overlay shown during audio recording
struct RecordingOverlayView: View {
    @ObservedObject var audioRecorder: AudioRecorder
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black
                .opacity(0.85)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top: Duration timer
                durationText
                    .padding(.top, 60)
                
                Spacer()
                
                // Center: Pulse animation
                pulseAnimation
                    .frame(width: 200, height: 200)
                
                Spacer()
                
                // Bottom section: Progress bar + instruction text
                VStack(spacing: 24) {
                    // Progress bar
                    progressBar
                        .frame(width: 280)
                    
                    // Instruction text
                    instructionText
                }
                .padding(.bottom, 80)
            }
        }
    }
    
    // MARK: - Subviews
    
    /// Duration timer display (00:00 format)
    private var durationText: some View {
        Text(audioRecorder.formattedDuration)
            .font(.system(size: 64, weight: .thin, design: .monospaced))
            .foregroundColor(.white)
            .accessibilityLabel("Kayıt süresi")
            .accessibilityValue(audioRecorder.formattedDuration)
    }
    
    /// Pulse/wave animation in center
    private var pulseAnimation: some View {
        ZStack {
            if reduceMotion {
                // Static version for reduced motion
                Circle()
                    .fill(Color.red.opacity(0.3))
                    .frame(width: 120, height: 120)
                
                Circle()
                    .fill(Color.red)
                    .frame(width: 80, height: 80)
            } else {
                // Animated pulse rings
                ForEach(0..<3) { index in
                    PulseRing(
                        delay: Double(index) * 0.4,
                        audioRecorder: audioRecorder
                    )
                }
                
                // Center recording indicator
                Circle()
                    .fill(Color.red)
                    .frame(width: 80, height: 80)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.white)
                            .frame(width: 32, height: 32)
                    )
            }
        }
    }
    
    /// Progress bar showing recording progress (0-30 seconds)
    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background track
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 8)
                
                // Progress fill
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [.red, .orange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * audioRecorder.progress, height: 8)
                    .animation(.linear(duration: 0.1), value: audioRecorder.progress)
            }
        }
        .frame(height: 8)
        .accessibilityLabel("Kayıt ilerlemesi")
        .accessibilityValue("\(Int(audioRecorder.progress * 100)) yüzde")
    }
    
    /// Instruction text at bottom
    private var instructionText: some View {
        Text("Bırakarak Durdur")
            .font(.system(size: 20, weight: .medium))
            .foregroundColor(.white.opacity(0.8))
            .accessibilityLabel("Kaydı durdurmak için basılı tutup bırakın")
    }
}

// MARK: - Pulse Ring Animation

/// Animated ring that expands and fades out
struct PulseRing: View {
    let delay: Double
    @ObservedObject var audioRecorder: AudioRecorder
    @State private var isAnimating = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        Circle()
            .stroke(Color.red.opacity(0.6), lineWidth: 2)
            .scaleEffect(isAnimating ? 2.5 : 1.0)
            .opacity(isAnimating ? 0 : 1)
            .onAppear {
                guard !reduceMotion else { return }
                startAnimation()
            }
            .onChange(of: audioRecorder.state.isRecording) { isRecording in
                if !isRecording {
                    isAnimating = false
                } else if !isAnimating {
                    startAnimation()
                }
            }
    }
    
    private func startAnimation() {
        // Initial delay based on ring index
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard audioRecorder.state.isRecording else { return }
            
            withAnimation(
                .easeOut(duration: 1.5)
                .repeatForever(autoreverses: false)
            ) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Preview

#if DEBUG
struct RecordingOverlayView_Previews: PreviewProvider {
    static var previews: some View {
        let recorder = AudioRecorder()
        
        Group {
            // Preview with recording state
            RecordingOverlayView(audioRecorder: recorder)
                .previewDisplayName("Recording State")
            
            // Preview with reduce motion
            RecordingOverlayView(audioRecorder: recorder)
                .environment(\.accessibilityReduceMotion, true)
                .previewDisplayName("Reduce Motion")
        }
    }
}
#endif

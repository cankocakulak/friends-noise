//
//  RecordingOverlayView.swift
//  friends-noise
//

import SwiftUI

struct RecordingOverlayView: View {
    @ObservedObject var audioRecorder: AudioRecorder
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    var body: some View {
        ZStack {
            Color.black
                .opacity(0.85)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                durationText
                    .padding(.top, 60)
                
                Spacer()
                
                pulseAnimation
                    .frame(width: 200, height: 200)
                
                Spacer()
                
                VStack(spacing: 24) {
                    progressBar
                        .frame(width: 280)
                    
                    instructionText
                }
                .padding(.bottom, 80)
            }
        }
    }
    
    private var durationText: some View {
        Text(audioRecorder.formattedDuration)
            .font(.system(size: 64, weight: .thin, design: .monospaced))
            .foregroundColor(.white)
            .accessibilityLabel("Recording duration")
            .accessibilityValue(audioRecorder.formattedDuration)
    }
    
    private var pulseAnimation: some View {
        ZStack {
            if reduceMotion {
                Circle()
                    .fill(Color.red.opacity(0.3))
                    .frame(width: 120, height: 120)
                
                Circle()
                    .fill(Color.red)
                    .frame(width: 80, height: 80)
            } else {
                ForEach(0..<3) { index in
                    PulseRing(
                        delay: Double(index) * 0.4,
                        audioRecorder: audioRecorder
                    )
                }
                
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
    
    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 8)
                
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
        .accessibilityLabel("Recording progress")
        .accessibilityValue("\(Int(audioRecorder.progress * 100)) percent")
    }
    
    private var instructionText: some View {
        Text("Tap the record button again to stop")
            .font(.system(size: 17, weight: .medium))
            .foregroundColor(.white.opacity(0.8))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
    }
}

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

#if DEBUG
struct RecordingOverlayView_Previews: PreviewProvider {
    static var previews: some View {
        let recorder = AudioRecorder()
        
        RecordingOverlayView(audioRecorder: recorder)
            .previewDisplayName("Recording State")
    }
}
#endif

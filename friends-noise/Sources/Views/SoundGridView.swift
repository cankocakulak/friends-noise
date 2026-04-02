//
//  SoundGridView.swift
//  friends-noise
//
//  Grid layout for sound buttons
//

import SwiftUI

/// Grid view displaying sound buttons
struct SoundGridView: View {
    @EnvironmentObject var soundStore: SoundStore
    @StateObject private var audioPlayer = AudioPlayer()
    
    // Callbacks for parent view
    var onShare: ((Sound) -> Void)?
    
    // Grid layout
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(soundStore.allSounds) { sound in
                    SoundButtonView(
                        sound: sound,
                        isPlaying: audioPlayer.currentlyPlayingSoundId == sound.id,
                        onTap: { playSound(sound) },
                        onShare: { onShare?(sound) },
                        onDelete: { deleteSound(sound) },
                        onToggleFavorite: { toggleFavorite(sound) }
                    )
                    .id(sound.id)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0).combined(with: .opacity),
                        removal: .scale(scale: 0).combined(with: .opacity)
                    ))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: soundStore.allSounds.count)
        }
    }
    
    // MARK: - Actions
    
    private func playSound(_ sound: Sound) {
        audioPlayer.play(sound: sound, store: soundStore)
    }
    
    private func deleteSound(_ sound: Sound) {
        do {
            try soundStore.deleteSound(sound)
        } catch {
            print("Failed to delete sound: \(error)")
        }
    }
    
    private func toggleFavorite(_ sound: Sound) {
        soundStore.toggleFavorite(sound)
        
        // VoiceOver announcement
        let message = sound.isFavorite ? "Favorilerden çıkarıldı" : "Favorilere eklendi"
        UIAccessibility.post(notification: .announcement, argument: message)
    }
}

// MARK: - Preview

#if DEBUG
struct SoundGridView_Previews: PreviewProvider {
    static var previews: some View {
        SoundGridView()
            .environmentObject(SoundStore())
    }
}
#endif

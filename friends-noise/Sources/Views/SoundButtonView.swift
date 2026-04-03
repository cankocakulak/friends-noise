//
//  SoundButtonView.swift
//  friends-noise
//

import SwiftUI

struct SoundButtonView: View {
    let sound: Sound
    let isPlaying: Bool
    let onTap: () -> Void
    let onShare: () -> Void
    let onDelete: () -> Void
    let onToggleFavorite: () -> Void
    
    @State private var isPressed = false
    @State private var showContextMenu = false
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
                isPressed = true
            }
            onTap()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation { isPressed = false }
            }
        } label: {
            VStack(spacing: 6) {
                Spacer(minLength: 4)
                
                Text(sound.emoji)
                    .font(.system(size: 36))
                    .scaleEffect(isPlaying ? 1.2 : 1.0)
                    .animation(.easeInOut(duration: 0.4).repeatForever(autoreverses: true), value: isPlaying)

                Text(sound.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                
                Spacer(minLength: 4)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isPlaying ? sound.cardColor.opacity(2) : sound.cardColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isPlaying ? Color.accentColor.opacity(0.5) : .clear, lineWidth: 2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.92 : 1.0)
        .shadow(color: .black.opacity(0.06), radius: isPlaying ? 8 : 3, y: isPlaying ? 4 : 2)
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .contextMenu {
            Button { onToggleFavorite() } label: {
                Label(sound.isFavorite ? "Favorilerden Çıkar" : "Favorilere Ekle",
                      systemImage: sound.isFavorite ? "heart.slash" : "heart")
            }
            Button { onShare() } label: {
                Label("Paylaş", systemImage: "square.and.arrow.up")
            }
            if !sound.isBuiltIn {
                Divider()
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label("Sil", systemImage: "trash")
                }
            }
        }
        .alert("Bu sesi silmek istediğine emin misin?", isPresented: $showDeleteConfirmation) {
            Button("İptal", role: .cancel) {}
            Button("Sil", role: .destructive, action: onDelete)
        } message: {
            Text("\(sound.name) kalıcı olarak silinecek.")
        }
        .accessibilityLabel(sound.name)
        .accessibilityHint(isPlaying ? "Çalıyor" : "Çalmak için dokun")
    }
}

#if DEBUG
struct SoundButtonView_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 12) {
            SoundButtonView(
                sound: Sound(name: "Fart", fileName: "fart", isBuiltIn: true),
                isPlaying: false,
                onTap: {}, onShare: {}, onDelete: {}, onToggleFavorite: {}
            )
            SoundButtonView(
                sound: Sound(name: "Laugh", fileName: "laugh", isBuiltIn: true),
                isPlaying: true,
                onTap: {}, onShare: {}, onDelete: {}, onToggleFavorite: {}
            )
            SoundButtonView(
                sound: Sound(name: "Air Horn", fileName: "air_horn", isBuiltIn: true),
                isPlaying: false,
                onTap: {}, onShare: {}, onDelete: {}, onToggleFavorite: {}
            )
        }
        .padding()
    }
}
#endif

//
//  SoundButtonView.swift
//  friends-noise
//
//  Individual sound button with animations and interactions
//

import SwiftUI

/// A button representing a single sound in the grid
struct SoundButtonView: View {
    let sound: Sound
    let isPlaying: Bool
    let onTap: () -> Void
    let onShare: () -> Void
    let onDelete: () -> Void
    let onToggleFavorite: () -> Void
    
    @State private var isPressed = false
    @State private var appearAnimation = false
    @State private var showContextMenu = false
    @State private var showDeleteConfirmation = false
    @GestureState private var longPressActive = false
    
    var body: some View {
        ZStack {
            // Button background
            buttonBackground
            
            // Content
            VStack(spacing: 8) {
                // Share icon (top-left)
                HStack {
                    shareButton
                    Spacer()
                    favoriteButton
                }
                .padding(8)
                
                Spacer()
                
                // Sound name
                Text(sound.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 12)
            }
        }
        .frame(height: 100)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
        .overlay(
            // Active state border glow
            RoundedRectangle(cornerRadius: 16)
                .stroke(isPlaying ? Color.orange : Color.clear, lineWidth: 3)
                .shadow(color: isPlaying ? Color.orange.opacity(0.5) : Color.clear, radius: 8)
        )
        .scaleEffect(appearAnimation ? 1.0 : 0.0)
        .opacity(appearAnimation ? 1.0 : 0.0)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onAppear {
            // Animate appearance when added to grid
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                appearAnimation = true
            }
        }
        .onTapGesture {
            onTap()
        }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 1.0)
                .updating($longPressActive) { value, state, _ in
                    state = value
                }
                .onEnded { _ in
                    showContextMenu = true
                }
        )
        .onChange(of: longPressActive) { isActive in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = isActive
            }
        }
        .confirmationDialog("Ses Seçenekleri", isPresented: $showContextMenu, titleVisibility: .visible) {
            Button("Paylaş", action: onShare)
            if !sound.isBuiltIn {
                Button("Sil", role: .destructive) {
                    showDeleteConfirmation = true
                }
            }
            Button("İptal", role: .cancel) {}
        }
        .alert("Bu sesi silmek istediğine emin misin?", isPresented: $showDeleteConfirmation) {
            Button("İptal", role: .cancel) {}
            Button("Sil", role: .destructive, action: onDelete)
        } message: {
            Text("\(sound.name) sesi kalıcı olarak silinecek.")
        }
    }
    
    // MARK: - Subviews
    
    private var buttonBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color(.systemBackground))
            .overlay(
                // Playing animation overlay
                Group {
                    if isPlaying {
                        playingPulseOverlay
                    }
                }
            )
    }
    
    private var playingPulseOverlay: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.orange.opacity(0.2))
            .overlay(
                GeometryReader { geometry in
                    Circle()
                        .fill(Color.orange.opacity(0.3))
                        .frame(width: 20, height: 20)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                        .modifier(PulseEffect())
                }
            )
    }
    
    private var shareButton: some View {
        Button(action: onShare) {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .frame(width: 28, height: 28)
                .background(Color(.secondarySystemBackground))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Paylaş")
    }
    
    private var favoriteButton: some View {
        Button(action: onToggleFavorite) {
            Image(systemName: sound.isFavorite ? "heart.fill" : "heart")
                .font(.system(size: 14))
                .foregroundColor(sound.isFavorite ? .red : .secondary)
                .frame(width: 28, height: 28)
                .background(Color(.secondarySystemBackground))
                .clipShape(Circle())
                .scaleEffect(sound.isFavorite ? 1.1 : 1.0)
                .animation(.spring(response: 0.2, dampingFraction: 0.5), value: sound.isFavorite)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(sound.isFavorite ? "Favorilerden çıkar" : "Favorilere ekle")
    }
}

// MARK: - Pulse Effect

/// Pulse animation effect for playing state
struct PulseEffect: ViewModifier {
    @State private var isAnimating = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isAnimating ? 3.0 : 1.0)
            .opacity(isAnimating ? 0 : 1)
            .onAppear {
                withAnimation(.easeOut(duration: 0.6).repeatForever(autoreverses: false)) {
                    isAnimating = true
                }
            }
    }
}

// MARK: - Preview

#if DEBUG
struct SoundButtonView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Normal state
            SoundButtonView(
                sound: Sound(name: "Test Sound", fileName: "test", isBuiltIn: false),
                isPlaying: false,
                onTap: {},
                onShare: {},
                onDelete: {},
                onToggleFavorite: {}
            )
            .previewDisplayName("Normal State")
            
            // Playing state
            SoundButtonView(
                sound: Sound(name: "Playing Sound", fileName: "test", isBuiltIn: false),
                isPlaying: true,
                onTap: {},
                onShare: {},
                onDelete: {},
                onToggleFavorite: {}
            )
            .previewDisplayName("Playing State")
            
            // Favorite state
            SoundButtonView(
                sound: Sound(name: "Favorite Sound", fileName: "test", isFavorite: true, isBuiltIn: false),
                isPlaying: false,
                onTap: {},
                onShare: {},
                onDelete: {},
                onToggleFavorite: {}
            )
            .previewDisplayName("Favorite State")
        }
        .frame(width: 150)
        .padding()
    }
}
#endif

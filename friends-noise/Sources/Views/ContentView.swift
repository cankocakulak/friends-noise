//
//  ContentView.swift
//  friends-noise
//
//  Main content view with recording and sound grid
//

import SwiftUI

enum TabSelection: Hashable {
    case all
    case favorites
    case recent
}

public struct ContentView: View {
    @EnvironmentObject var soundStore: SoundStore
    
    public init() {}
    @StateObject private var audioRecorder = AudioRecorder()
    @StateObject private var audioPlayer = AudioPlayer()
    @StateObject private var shareHelper = ShareHelper()
    
    @State private var isShowingOverlay = false
    @State private var isProcessingRecording = false
    @State private var toastMessage: String?
    @State private var showToast = false
    @State private var selectedTab: TabSelection = Self.initialTabSelection()
    @State private var renameTarget: Sound?
    @State private var renameText = ""
    
    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private static func initialTabSelection() -> TabSelection {
        switch ProcessInfo.processInfo.environment[SharedConstants.screenshotTabEnvKey]?.lowercased() {
        case "favorites":
            return .favorites
        case "recent":
            return .recent
        default:
            return .all
        }
    }
    
    public var body: some View {
        ZStack {
            VStack(spacing: 0) {
                tabContent
                    .frame(maxHeight: .infinity)
                
                tabBar
            }
            
            if audioRecorder.state.isRecording || isShowingOverlay {
                RecordingOverlayView(audioRecorder: audioRecorder)
                    .transition(.opacity.animation(.easeInOut(duration: 0.2)))
                    .onTapGesture {
                        if audioRecorder.state.isRecording {
                            stopRecording()
                        }
                    }
            }
            
            if isProcessingRecording {
                processingOverlay
                    .transition(.opacity.animation(.easeInOut(duration: 0.2)))
            }
            
            if showToast, let message = toastMessage {
                ToastView(message: message, isShowing: $showToast)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: audioRecorder.state.isRecording)
        .animation(.easeInOut(duration: 0.2), value: isProcessingRecording)
        .onAppear {
            if ProcessInfo.processInfo.environment[SharedConstants.screenshotModeEnvKey] == "1" {
                selectedTab = Self.initialTabSelection()
                presentScreenshotScenarioIfNeeded()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .showToast)) { notification in
            if let message = notification.userInfo?["message"] as? String {
                showToast(message: message)
            }
        }
        .onChange(of: audioRecorder.state) { newState in
            handleRecordingStateChange(newState)
        }
        .sheet(isPresented: $shareHelper.isPresentingShareSheet) {
            if let url = shareHelper.shareURL {
                ShareSheet(
                    items: [url],
                    excludedActivityTypes: [
                        .addToReadingList,
                        .assignToContact,
                        .print
                    ]
                )
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("playSoundFromWidget"))) { notification in
            if let idString = notification.userInfo?["soundID"] as? String,
               let uuid = UUID(uuidString: idString),
               let sound = soundStore.allSounds.first(where: { $0.id == uuid }) {
                playSound(sound)
            }
        }
        .alert("Rename Sound", isPresented: Binding(
            get: { renameTarget != nil },
            set: { if !$0 { renameTarget = nil } }
        )) {
            TextField("Sound name", text: $renameText)
            Button("Cancel", role: .cancel) { renameTarget = nil }
            Button("Save") {
                if let sound = renameTarget, !renameText.trimmingCharacters(in: .whitespaces).isEmpty {
                    soundStore.renameSound(sound, newName: renameText.trimmingCharacters(in: .whitespaces))
                }
                renameTarget = nil
            }
        } message: {
            Text("Enter a new name for this sound.")
        }
    }
    
    // MARK: - Subviews
    
    private var tabContent: some View {
        ZStack {
            switch selectedTab {
            case .all:
                allSoundsView
                    .transition(.asymmetric(
                        insertion: .move(edge: selectedTab == .favorites ? .leading : .trailing)
                            .combined(with: .opacity),
                        removal: .move(edge: selectedTab == .favorites ? .trailing : .leading)
                            .combined(with: .opacity)
                    ))
            case .favorites:
                favoritesView
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            case .recent:
                recentView
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }
    
    private var tabBar: some View {
        HStack(spacing: 0) {
            TabBarButton(
                title: "All",
                icon: "square.grid.2x2",
                isSelected: selectedTab == .all
            ) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = .all
                }
            }
            
            TabBarButton(
                title: "Favorites",
                icon: "heart",
                isSelected: selectedTab == .favorites
            ) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = .favorites
                }
            }
            
            TabBarButton(
                title: "Recent",
                icon: "clock",
                isSelected: selectedTab == .recent
            ) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = .recent
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(Color(.separator)),
            alignment: .top
        )
    }
    
    private var allSoundsView: some View {
        VStack(spacing: 0) {
            headerView
            soundGridView(sounds: soundStore.allSounds)
        }
    }
    
    private var favoritesView: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Favorites")
                        .font(.system(size: 28, weight: .bold))
                    
                    Text("\(soundStore.favoriteSounds.count) sounds")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 12)
            
            if soundStore.favoriteSounds.isEmpty {
                emptyFavoritesView
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(soundStore.favoriteSounds) { sound in
                            SoundButtonView(
                                sound: sound,
                                isPlaying: audioPlayer.currentlyPlayingSoundId == sound.id,
                                onTap: { playSound(sound) },
                                onShare: { shareSound(sound) },
                                onDelete: { deleteSound(sound) },
                                onToggleFavorite: { toggleFavorite(sound) },
                                onRename: { beginRename(sound) }
                            )
                            .id(sound.id)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: soundStore.favoriteSounds.count)
                }
            }
        }
    }
    
    private var emptyFavoritesView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "heart.slash")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            Text("No favorites yet")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Text("Tap the heart icon on a sound to add it to your favorites")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var recentView: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recent")
                        .font(.system(size: 28, weight: .bold))
                    
                    let recentCount = RecentSoundsManager.shared.resolvedSounds(from: soundStore).count
                    Text("\(recentCount) sounds")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 12)
            
            let recentSounds = RecentSoundsManager.shared.resolvedSounds(from: soundStore)
            
            if recentSounds.isEmpty {
                emptyRecentView
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(recentSounds) { sound in
                            SoundButtonView(
                                sound: sound,
                                isPlaying: audioPlayer.currentlyPlayingSoundId == sound.id,
                                onTap: { playSound(sound) },
                                onShare: { shareSound(sound) },
                                onDelete: { deleteSound(sound) },
                                onToggleFavorite: { toggleFavorite(sound) },
                                onRename: { beginRename(sound) }
                            )
                            .id(sound.id)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: recentSounds.count)
                }
            }
        }
    }
    
    private var emptyRecentView: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            Text("No sounds played yet")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Text("Tap a sound to play it — recently played sounds will appear here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var headerView: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Friends Noise")
                        .font(.system(size: 28, weight: .bold))
                    
                    Text("\(soundStore.allSounds.count) sounds")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Menu {
                    Button {
                        soundStore.restoreDefaultSounds()
                    } label: {
                        Label("Restore Default Sounds", systemImage: "arrow.counterclockwise")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 22))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            
            recordButtonSection
                .padding(.vertical, 12)
        }
        .background(Color(.systemBackground))
    }
    
    private var recordButtonSection: some View {
        HStack(spacing: 16) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(audioRecorder.state.isRecording ? Color.red.opacity(0.3) : Color.red)
                    .frame(width: 72, height: 72)
                
                Image(systemName: audioRecorder.state.isRecording ? "stop.fill" : "mic.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white)
            }
            .scaleEffect(audioRecorder.state.isRecording ? 1.1 : 1.0)
            .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: audioRecorder.state.isRecording)
            .onTapGesture {
                if audioRecorder.state.isRecording {
                    stopRecording()
                } else if !isProcessingRecording {
                    isShowingOverlay = true
                    startRecording()
                }
            }
            .accessibilityLabel("Record sound")
            .accessibilityHint(audioRecorder.state.isRecording ? "Tap to stop recording" : "Tap to start recording")
            
            Spacer()
        }
    }
    
    private func soundGridView(sounds: [Sound]) -> some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(sounds) { sound in
                    SoundButtonView(
                        sound: sound,
                        isPlaying: audioPlayer.currentlyPlayingSoundId == sound.id,
                        onTap: { playSound(sound) },
                        onShare: { shareSound(sound) },
                        onDelete: { deleteSound(sound) },
                        onToggleFavorite: { toggleFavorite(sound) },
                        onRename: { beginRename(sound) }
                    )
                    .id(sound.id)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: sounds.count)
        }
    }

    private func presentScreenshotScenarioIfNeeded() {
        guard let scenario = ProcessInfo.processInfo.environment[SharedConstants.screenshotScenarioEnvKey]?.lowercased() else {
            return
        }

        guard scenario == "share" else { return }

        guard let shareTarget = soundStore.allSounds.first(where: { $0.fileName == "victory" }) else {
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            shareHelper.share(sound: shareTarget)
        }
    }
    
    private var processingOverlay: some View {
        ZStack {
            Color.black
                .opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                
                Text("Processing sound...")
                    .font(.headline)
                    .foregroundColor(.white)
            }
        }
    }
    
    // MARK: - Actions
    
    private func startRecording() {
        print("[Recording] startRecording called, state=\(audioRecorder.state)")
        Task {
            do {
                try await audioRecorder.startRecording()
                print("[Recording] recording started OK")
            } catch AudioRecorderError.recordingTooShort {
                isShowingOverlay = false
            } catch {
                print("[Recording] start error: \(error)")
                showToast(message: error.localizedDescription)
                isShowingOverlay = false
            }
        }
    }
    
    private func stopRecording() {
        Task {
            do {
                if let fileURL = try await audioRecorder.stopRecording() {
                    await MainActor.run {
                        isProcessingRecording = true
                        isShowingOverlay = false
                    }
                    
                    await processRecordedSound(fileURL: fileURL)
                } else {
                    await MainActor.run {
                        isShowingOverlay = false
                    }
                }
            } catch AudioRecorderError.recordingTooShort {
                await MainActor.run {
                    showToast(message: "Recording too short")
                    isShowingOverlay = false
                }
            } catch {
                print("Failed to stop recording: \(error)")
                await MainActor.run {
                    showToast(message: error.localizedDescription)
                    isShowingOverlay = false
                }
            }
        }
    }
    
    private func processRecordedSound(fileURL: URL) async {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let fileName = "recording_\(timestamp)"
        
        guard let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            await MainActor.run {
                isProcessingRecording = false
                showToast(message: "Could not save file")
            }
            return
        }
        
        let destinationURL = documentsPath.appendingPathComponent(fileName).appendingPathExtension("m4a")
        
        do {
            try FileManager.default.copyItem(at: fileURL, to: destinationURL)
            
            await MainActor.run {
                _ = soundStore.addSound(name: "Recording \(soundStore.userSounds.count + 1)", fileName: fileName)
                isProcessingRecording = false
            }
            
        } catch {
            await MainActor.run {
                isProcessingRecording = false
                showToast(message: "Could not save recording")
            }
        }
    }
    
    private func handleRecordingStateChange(_ state: RecordingState) {
        if case .error(let error) = state {
            if case .recordingTooShort = error {
                showToast(message: "Recording too short")
                isShowingOverlay = false
            }
        }
    }
    
    private func playSound(_ sound: Sound) {
        audioPlayer.play(sound: sound, store: soundStore)
    }
    
    private func shareSound(_ sound: Sound) {
        shareHelper.share(sound: sound)
    }
    
    private func deleteSound(_ sound: Sound) {
        soundStore.deleteSound(sound)
    }
    
    private func toggleFavorite(_ sound: Sound) {
        soundStore.toggleFavorite(sound)
        
        #if os(iOS)
        let message = sound.isFavorite ? "Removed from favorites" : "Added to favorites"
        UIAccessibility.post(notification: .announcement, argument: message)
        #endif
    }
    
    private func beginRename(_ sound: Sound) {
        renameText = sound.name
        renameTarget = sound
    }
    
    private func showToast(message: String) {
        toastMessage = message
        showToast = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                self.showToast = false
            }
        }
    }
}

// MARK: - Toast View

struct ToastView: View {
    let message: String
    @Binding var isShowing: Bool
    
    var body: some View {
        VStack {
            HStack {
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding()
            .background(Color.black.opacity(0.8))
            .cornerRadius(8)
            .padding(.horizontal, 20)
            .padding(.top, 60)
            
            Spacer()
        }
    }
}

// MARK: - Tab Bar Button

struct TabBarButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                
                Text(title)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
            }
            .foregroundColor(isSelected ? .accentColor : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(isSelected ? "Selected" : "Tap to select")
    }
}

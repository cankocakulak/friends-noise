//
//  friends_noiseApp.swift
//  friends-noise
//

import SwiftUI

@main
struct friends_noiseApp: App {
    @StateObject private var soundStore = SoundStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(soundStore)
        }
    }
}

// Platform-specific entry point for macOS preview/development
#if os(macOS)
@available(macOS 13.0, *)
struct MacContentView: View {
    var body: some View {
        ContentView()
    }
}
#endif

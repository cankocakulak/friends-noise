//
//  friends_noiseApp.swift
//  friends-noise
//

import SwiftUI

@main
struct friends_noiseApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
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

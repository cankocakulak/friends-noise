//
//  ContentView.swift
//  friends-noise
//

import SwiftUI

@available(iOS 16.0, macOS 13.0, *)
struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "speaker.wave.2.fill")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Friends Noise")
                .font(.title)
            Text("Soundboard App")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

// Preview disabled in package mode - use Xcode for live preview

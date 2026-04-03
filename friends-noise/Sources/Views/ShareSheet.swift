//
//  ShareSheet.swift
//  friends-noise
//
//  UIActivityViewController wrapper for sharing sounds
//

import SwiftUI
#if os(iOS)
import UIKit

/// A SwiftUI wrapper for UIActivityViewController
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    let excludedActivityTypes: [UIActivity.ActivityType]?
    let completion: (() -> Void)?
    
    init(
        items: [Any],
        excludedActivityTypes: [UIActivity.ActivityType]? = nil,
        completion: (() -> Void)? = nil
    ) {
        self.items = items
        self.excludedActivityTypes = excludedActivityTypes
        self.completion = completion
    }
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        
        controller.excludedActivityTypes = excludedActivityTypes
        
        controller.completionWithItemsHandler = { _, _, _, _ in
            completion?()
        }
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}

// MARK: - View Extension for Share Sheet

extension View {
    /// Presents a share sheet for the given URL
    func shareSheet(
        isPresented: Binding<Bool>,
        url: URL?,
        completion: (() -> Void)? = nil
    ) -> some View {
        self.sheet(isPresented: isPresented) {
            if let url = url {
                ShareSheet(
                    items: [url],
                    excludedActivityTypes: [
                        .addToReadingList,
                        .assignToContact,
                        .print
                    ],
                    completion: completion
                )
            }
        }
    }
}

#endif

// MARK: - Share Helper

/// Helper class for handling share functionality
@MainActor
class ShareHelper: ObservableObject {
    @Published var isPresentingShareSheet = false
    @Published var shareURL: URL?
    
    /// Prepares a sound file for sharing
    func prepareForSharing(sound: Sound) -> URL? {
        guard let fileURL = sound.fileURL else {
            return nil
        }
        
        // Verify the file exists
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        
        return fileURL
    }
    
    /// Presents the share sheet for a sound
    func share(sound: Sound) {
        guard let url = prepareForSharing(sound: sound) else {
            return
        }
        
        shareURL = url
        isPresentingShareSheet = true
    }
    
    /// Dismisses the share sheet
    func dismiss() {
        isPresentingShareSheet = false
        shareURL = nil
    }
}

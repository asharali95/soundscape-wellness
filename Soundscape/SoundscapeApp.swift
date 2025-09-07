//
//  SoundscapeApp.swift
//  Soundscape
//
//  Created by Macbook on 07/09/2025.
//

import SwiftUI

@main
struct SoundscapeApp: App {
    var body: some Scene {
              WindowGroup {
            ContentView()
                .environment(\.dependencies, DependencyContainer.shared)
        }
    }
}

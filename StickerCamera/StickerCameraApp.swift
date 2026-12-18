//
//  StickerCameraApp.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI
import TipKit

@main
struct StickerCameraApp: App {
    init() {
        try? Tips.configure()
    }

    var body: some Scene {
        WindowGroup {
            CameraView()
        }
    }
}

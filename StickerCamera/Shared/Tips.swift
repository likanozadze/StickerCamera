//
//  Tips.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 18/12/2026.
//

import SwiftUI
import TipKit


struct ShutterTip: Tip {
    @Parameter static var tookPhoto: Bool = false

    var title: Text { Text("Photograph a dog") }
    var message: Text? { Text("The app spots dogs and offers to make a sticker.") }
    var image: Image? { Image(systemName: "pawprint.fill") }

    var rules: [Rule] {
        #Rule(Self.$tookPhoto) { $0 == false }
    }
}


struct StickerTrayTip: Tip {
    var title: Text { Text("Your stickers") }
    var message: Text? { Text("Tap to see and share them. They're in your Messages stickers too.") }
    var image: Image? { Image(systemName: "face.smiling") }

    var rules: [Rule] {
        #Rule(ShutterTip.$tookPhoto) { $0 == true }
    }
}


struct DeleteStickerTip: Tip {
    var title: Text { Text("Long-press to delete") }
    var message: Text? { Text("Press and hold a sticker to delete it.") }
    var image: Image? { Image(systemName: "hand.tap") }
}


struct DeletePhotoTip: Tip {
    var title: Text { Text("Long-press to delete") }
    var message: Text? { Text("Press and hold a photo to delete it.") }
    var image: Image? { Image(systemName: "hand.tap") }
}

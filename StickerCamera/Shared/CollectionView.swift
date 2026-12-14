//
//  CollectionView.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

/// Everything you've made: your photos and your stickers.
struct CollectionView: View {
    enum Tab: String, CaseIterable {
        case photos = "Photos"
        case stickers = "Stickers"
    }

    let library: PhotoLibrary
    @State private var tab = Tab.photos

    var body: some View {
        Group {
            switch tab {
            case .photos: PhotosView(library: library)
            case .stickers: StickersView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .bottomBar(icon: "xmark", label: "Close") { tabs }
    }

    private var tabs: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { item in
                Button {
                    tab = item
                } label: {
                    Text(item.rawValue)
                        .fontWeight(.semibold)
                        .foregroundStyle(item == tab ? Color(0x17161A) : Color(0xC9C5CE))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(item == tab ? Color(0xFFC93C) : .clear, in: .capsule)
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(item == tab ? .isSelected : [])
            }
        }
        .padding(4)
        .frame(height: 62)
        .background(Color(0x1E1E1E), in: .capsule)
    }
}

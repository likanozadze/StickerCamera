//
//  GrowTransition.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

extension View {
    /// Opens a screen by growing it out of the thing you tapped. Before iOS 18 it slides in instead.
    @ViewBuilder
    func grows(from id: some Hashable, in animation: Namespace.ID) -> some View {
        if #available(iOS 18, *) {
            navigationTransition(.zoom(sourceID: id, in: animation))
        } else {
            self
        }
    }

    @ViewBuilder
    func growSource(_ id: some Hashable, in animation: Namespace.ID) -> some View {
        if #available(iOS 18, *) {
            matchedTransitionSource(id: id, in: animation)
        } else {
            self
        }
    }
}

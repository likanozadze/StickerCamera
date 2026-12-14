//
//  ZoomRoller.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

/// A little wheel of zoom numbers. Swipe it and it spins, then snaps to a number.
struct ZoomRoller: View {
    let levels: [Double]
    let onChange: (Double) -> Void

    private let rowHeight: CGFloat = 35
    private let size: CGFloat = 64

    /// The row in the middle. The numbers repeat many times, so the wheel feels endless.
    @State private var row: Int?

    init(levels: [Double], onChange: @escaping (Double) -> Void) {
        self.levels = levels
        self.onChange = onChange
        // Start on 1x, halfway down the list.
        _row = State(initialValue: levels.count * 100 + (levels.firstIndex(of: 1) ?? 0))
    }

    private var zoom: Double { levels[(row ?? 0) % levels.count] }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(0..<levels.count * 200, id: \.self) { row in
                    number(levels[row % levels.count])
                        .frame(width: size, height: rowHeight)
                        .visualEffect { content, proxy in
                            // Tilt each number by its distance from the middle, like a real wheel.
                            let distance = proxy.frame(in: .scrollView).midY - 32
                            return content.rotation3DEffect(.degrees(-distance * 1.3), axis: (1, 0, 0))
                        }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.vertical, (size - rowHeight) / 2)
        .scrollPosition(id: $row, anchor: .center)
        .scrollTargetBehavior(.viewAligned(limitBehavior: .never))
        .scrollIndicators(.hidden)
        .frame(width: size, height: size)
        .background(wheelColor)
        .overlay(shading)
        .clipShape(.rect(cornerRadius: 7))
        .recessed(in: .rect(cornerRadius: 9), rim: 4)
        .sensoryFeedback(.selection, trigger: row)
        .onChange(of: row) { onChange(zoom) }
        .accessibilityElement()
        .accessibilityLabel("Zoom")
        .accessibilityValue("\(zoom.formatted()) times")
        .accessibilityAdjustableAction { direction in
            row = (row ?? 0) + (direction == .increment ? 1 : -1)
        }
    }

    @ViewBuilder
    private func number(_ level: Double) -> some View {
        if level == 0.5 {
            ZStack {
                Text("1").offset(x: -11, y: -8)
                Capsule().frame(width: 34, height: 4).rotationEffect(.degrees(-42))
                Text("2").offset(x: 11, y: 9)
            }
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(Color.numbers)
        } else {
            Text(level.formatted())
                .font(.system(size: 27, weight: .semibold))
                .foregroundStyle(Color.numbers)
        }
    }

    private var wheelColor: LinearGradient {
        LinearGradient([
            .init(color: Color(0xA51C35), location: 0),
            .init(color: Color(0xE8394C), location: 0.14),
            .init(color: Color(0xD42B41), location: 0.5),
            .init(color: Color(0xA91D3A), location: 0.82),
            .init(color: Color(0x6E0D2C), location: 1)
        ])
    }

    /// Darkens the top and bottom so the wheel looks curved.
    private var shading: some View {
        LinearGradient([
            .init(color: Color(0x5E0A24).opacity(0.55), location: 0),
            .init(color: .clear, location: 0.3),
            .init(color: .clear, location: 0.7),
            .init(color: Color(0x4A0620).opacity(0.6), location: 1)
        ])
        .allowsHitTesting(false)
    }
}

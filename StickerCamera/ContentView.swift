//
//  ContentView.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var camera = CameraManager()
    @State private var shutterTapCount = 0
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if camera.isAuthorized {
                // Live Camera Feed + 3x3 Grid Overlay
                ZStack {
                    CameraPreviewView(session: camera.session)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                    
                    GridOverlay()
                }
                .padding(.horizontal, 12)
                .padding(.top, 16)
                .padding(.bottom, 120)
                
                // Bottom Shutter Control
                VStack {
                    Spacer()
                    Button {
                        shutterTapCount += 1
                        camera.takePhoto()
                    } label: {
                        ZStack {
                            Circle()
                                .strokeBorder(.white, lineWidth: 4)
                                .frame(width: 76, height: 76)
                            Circle()
                                .fill(.white)
                                .frame(width: 62, height: 62)
                        }
                    }
                    .sensoryFeedback(.impact(weight: .medium), trigger: shutterTapCount)
                    .padding(.bottom, 24)
                }
            } else {
                ContentUnavailableView(
                    "Camera Access Needed",
                    systemImage: "camera.fill",
                    description: Text("Enable camera access in Settings to spot dogs and make stickers.")
                )
                .preferredColorScheme(.dark)
            }
        }
        .task {
            await camera.checkPermissionAndStart()
        }
        // Step 2 Hook: Appears right after you take a photo
        .sheet(item: $camera.capturedImage) { photo in
            CapturedPhotoPreview(image: photo) {
                camera.capturedImage = nil
            }
        }
    }
}

// Simple 3x3 framing grid inspired by !Camera
struct GridOverlay: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let w = geo.size.width
                let h = geo.size.height
                
                // Vertical lines
                path.move(to: CGPoint(x: w / 3, y: 0))
                path.addLine(to: CGPoint(x: w / 3, y: h))
                path.move(to: CGPoint(x: 2 * w / 3, y: 0))
                path.addLine(to: CGPoint(x: 2 * w / 3, y: h))
                
                // Horizontal lines
                path.move(to: CGPoint(x: 0, y: h / 3))
                path.addLine(to: CGPoint(x: w, y: h / 3))
                path.move(to: CGPoint(x: 0, y: 2 * h / 3))
                path.addLine(to: CGPoint(x: w, y: 2 * h / 3))
            }
            .stroke(.white.opacity(0.25), lineWidth: 1)
        }
        .allowsHitTesting(false)
    }
}

// Temporary sheet to verify capture works before adding Vision in Step 2
struct CapturedPhotoPreview: View {
    let image: UIImage
    let onRetake: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding()
            
            Text("Step 2 will run dog detection here!")
                .font(.headline)
            
            Button("Retake", action: onRetake)
                .buttonStyle(.borderedProminent)
        }
    }
}

// Makes UIImage work cleanly with SwiftUI's .sheet(item:)
extension UIImage: @retroactive Identifiable {
    public var id: ObjectIdentifier { ObjectIdentifier(self) }
}

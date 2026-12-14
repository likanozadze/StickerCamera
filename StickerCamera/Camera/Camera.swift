//
//  Camera.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

@preconcurrency import AVFoundation
import Photos
import SwiftUI

/// Runs the camera, takes photos and saves them.
@Observable
class Camera: NSObject, AVCapturePhotoCaptureDelegate {
    var message: String?
    /// Set when the photo you just took has a dog in it.
    var dog: Dog?

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()

    /// The back camera. On iPhones with several lenses, iOS switches between them as you zoom.
    private let device = AVCaptureDevice.default(.builtInTripleCamera, for: .video, position: .back)
        ?? AVCaptureDevice.default(.builtInDualWideCamera, for: .video, position: .back)
        ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)

    /// With an ultra-wide lens, iOS counts zoom from that lens, so its "2" is our normal 1x.
    private var normalZoom: Double {
        device?.virtualDeviceSwitchOverVideoZoomFactors.first?.doubleValue ?? 1
    }

    /// 0.5x needs an ultra-wide lens. (With no camera, as in the Simulator, show all three.)
    var zoomLevels: [Double] {
        device == nil || normalZoom > 1 ? [0.5, 1, 2] : [1, 2]
    }

    /// Asks for permission, then connects the camera to the photo output.
    @MainActor
    func start() async {
        guard await AVCaptureDevice.requestAccess(for: .video) else {
            message = "Allow camera access in Settings."
            return
        }
        guard let device,
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input), session.canAddOutput(output) else {
            message = "No camera found. Run the app on an iPhone."
            return
        }

        session.beginConfiguration()
        session.sessionPreset = .photo
        session.addInput(input)
        session.addOutput(output)
        output.connection(with: .video)?.videoRotationAngle = 90 // Portrait
        session.commitConfiguration()
        setZoom(1, smoothly: false)

        // startRunning() is slow, so keep it off the main thread.
        let session = session
        DispatchQueue.global().async { session.startRunning() }
    }

    /// Zooms to a level such as 0.5, 1 or 2.
    func setZoom(_ level: Double, smoothly: Bool = true) {
        guard let device, (try? device.lockForConfiguration()) != nil else { return }
        let factor = level * normalZoom
        if smoothly {
            device.ramp(toVideoZoomFactor: factor, withRate: 12)
        } else {
            device.videoZoomFactor = factor
        }
        device.unlockForConfiguration()
    }

    func takePhoto() {
        guard session.isRunning else { return }
        output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
    }

    /// iOS calls this when the photo is ready.
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation() else { return }

        PHPhotoLibrary.shared().performChanges {
            PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
        } completionHandler: { saved, _ in
            DispatchQueue.main.async {
                self.message = saved ? nil : "Couldn't save the photo. Allow Photos access in Settings."
            }
        }

        // Looking for a dog takes a moment, so keep it off the main thread.
        DispatchQueue.global(qos: .userInitiated).async {
            let dog = DogSpotter.findDog(in: data)
            DispatchQueue.main.async {
                if self.dog == nil { self.dog = dog }
            }
        }
    }
}

//
//  Camera.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

@preconcurrency import AVFoundation
import Photos
import SwiftUI


@Observable
class Camera: NSObject, AVCapturePhotoCaptureDelegate {
    var message: String?

    var dog: Dog?
    
    var savedCount = 0

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()


    private let device = AVCaptureDevice.default(.builtInTripleCamera, for: .video, position: .back)
        ?? AVCaptureDevice.default(.builtInDualWideCamera, for: .video, position: .back)
        ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)

    private var normalZoom: Double {
        device?.virtualDeviceSwitchOverVideoZoomFactors.first?.doubleValue ?? 1
    }


    var zoomLevels: [Double] {
        device == nil || normalZoom > 1 ? [0.5, 1, 2] : [1, 2]
    }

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
        output.connection(with: .video)?.videoRotationAngle = 90
        session.commitConfiguration()
        setZoom(1, smoothly: false)

     
        let session = session
        DispatchQueue.global().async { session.startRunning()
            session.startRunning()
            print("🎥 Camera running:", session.isRunning)
        }
    }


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

   
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation() else { return }
        print("📸 Got a photo: \(data.count) bytes")
                try? PhotoStore.save(data)
                DispatchQueue.main.async { self.savedCount += 1 }
        
        PHPhotoLibrary.shared().performChanges {
            PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
        } completionHandler: { saved, _ in
            print(saved ? "💾 Saved to Photos" : "❌ Not saved: \(String(describing: error))")
            
            DispatchQueue.main.async {
                self.message = saved ? nil : "Couldn't save the photo. Allow Photos access in Settings."
            }
        }

        DispatchQueue.global(qos: .userInitiated).async {
            let dog = DogSpotter.findDog(in: data)
            DispatchQueue.main.async {
                if self.dog == nil { self.dog = dog }
            }
        }
    }
}

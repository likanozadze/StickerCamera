//
//  CameraManager.swift
//  StickerCamera
//
//  Created by Lika Nozadze on 14/12/2026.
//

import AVFoundation
import SwiftUI
import Observation

@Observable
final class CameraManager: NSObject {

    var isAuthorized = false
    var capturedImage: UIImage?
    

    let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "com.dogstickers.cameraQueue")
    private var isConfigured = false
    

    func checkPermissionAndStart() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            await MainActor.run { isAuthorized = true }
            configureAndStartSession()
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            await MainActor.run { isAuthorized = granted }
            if granted { configureAndStartSession() }
        default:
            await MainActor.run { isAuthorized = false }
        }
    }
    

    private func configureAndStartSession() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            
            if !self.isConfigured {
                self.session.beginConfiguration()
                self.session.sessionPreset = .photo
                
       
                guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                      let input = try? AVCaptureDeviceInput(device: camera),
                      self.session.canAddInput(input),
                      self.session.canAddOutput(self.photoOutput) else {
                    self.session.commitConfiguration()
                    return
                }
                
                self.session.addInput(input)
                self.session.addOutput(self.photoOutput)
                self.session.commitConfiguration()
                self.isConfigured = true
            }
            
            if !self.session.isRunning {
                self.session.startRunning()
            }
        }
    }
    
 
    func takePhoto() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            let settings = AVCapturePhotoSettings()
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }
}


extension CameraManager: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        guard error == nil,
              let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            return
        }
        
     
        Task { @MainActor in
            self.capturedImage = image
        }
    }
}

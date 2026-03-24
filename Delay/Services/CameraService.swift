import SwiftUI
import AVFoundation

@Observable
@MainActor
final class CameraService: NSObject {
    var capturedImage: UIImage?
    var isAuthorized: Bool = false
    var isSessionRunning: Bool = false

    private var session: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?

    var previewLayer: AVCaptureVideoPreviewLayer? {
        guard let session else { return nil }
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        return layer
    }

    func checkPermission() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isAuthorized = true
        case .notDetermined:
            Task {
                isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
            }
        default:
            isAuthorized = false
        }
    }

    func startSession() {
        #if targetEnvironment(simulator)
        isSessionRunning = true
        return
        #else
        guard isAuthorized else { return }

        let session = AVCaptureSession()
        session.sessionPreset = .photo

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera) else { return }

        let output = AVCapturePhotoOutput()

        if session.canAddInput(input) && session.canAddOutput(output) {
            session.addInput(input)
            session.addOutput(output)
            self.session = session
            self.photoOutput = output

            Task.detached { [session] in
                session.startRunning()
                await MainActor.run {
                    self.isSessionRunning = true
                }
            }
        }
        #endif
    }

    func stopSession() {
        #if targetEnvironment(simulator)
        isSessionRunning = false
        return
        #else
        Task.detached { [session] in
            session?.stopRunning()
            await MainActor.run {
                self.isSessionRunning = false
                self.session = nil
                self.photoOutput = nil
            }
        }
        #endif
    }

    func capturePhoto() {
        #if targetEnvironment(simulator)
        // Simulate a captured photo
        capturedImage = UIImage(systemName: "photo.fill")
        return
        #else
        guard let photoOutput else { return }
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
        #endif
    }
}

extension CameraService: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }

        Task { @MainActor in
            self.capturedImage = image
        }
    }
}

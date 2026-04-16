import SwiftUI
import AVFoundation

@Observable
@MainActor
final class CameraService: NSObject {
    var capturedImage: UIImage?
    var isAuthorized: Bool = false
    var isSessionRunning: Bool = false
    var cameraPosition: AVCaptureDevice.Position = .back

    private(set) var session: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?

    func checkPermission() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isAuthorized = true
        case .notDetermined:
            isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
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

        let position = cameraPosition
        let unsafeSelf = self

        Task.detached {
            let session = AVCaptureSession()
            session.sessionPreset = .photo

            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
                  let input = try? AVCaptureDeviceInput(device: camera) else { return }

            let output = AVCapturePhotoOutput()

            guard session.canAddInput(input) && session.canAddOutput(output) else { return }

            session.addInput(input)
            session.addOutput(output)
            session.startRunning()

            nonisolated(unsafe) let sendableSession = session
            nonisolated(unsafe) let sendableOutput = output
            await MainActor.run {
                unsafeSelf.session = sendableSession
                unsafeSelf.photoOutput = sendableOutput
                unsafeSelf.isSessionRunning = true
            }
        }
        #endif
    }

    func stopSession() {
        #if targetEnvironment(simulator)
        isSessionRunning = false
        return
        #else
        nonisolated(unsafe) let currentSession = self.session
        self.isSessionRunning = false
        self.session = nil
        self.photoOutput = nil
        Task.detached {
            currentSession?.stopRunning()
        }
        #endif
    }

    func flipCamera() {
        #if targetEnvironment(simulator)
        cameraPosition = (cameraPosition == .back) ? .front : .back
        return
        #else
        guard let session else { return }

        let newPosition: AVCaptureDevice.Position = (cameraPosition == .back) ? .front : .back
        nonisolated(unsafe) let capturedSession = session

        Task.detached {
            guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: newPosition),
                  let newInput = try? AVCaptureDeviceInput(device: camera) else { return }

            capturedSession.beginConfiguration()
            if let currentInput = capturedSession.inputs.first as? AVCaptureDeviceInput {
                capturedSession.removeInput(currentInput)
            }
            if capturedSession.canAddInput(newInput) {
                capturedSession.addInput(newInput)
            }
            capturedSession.commitConfiguration()

            await MainActor.run {
                self.cameraPosition = newPosition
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

import SwiftUI
import AVFoundation

struct CameraOverlay: View {
    let onCapture: () -> Void
    let onCancel: () -> Void

    @State private var cameraService = CameraService()
    @State private var hasCapturing = false

    var body: some View {
        ZStack {
            // Camera preview or simulator fallback
            cameraPreview
                .ignoresSafeArea()

            // Gradient overlays
            VStack {
                LinearGradient(
                    colors: [.black.opacity(0.7), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 140)

                Spacer()

                LinearGradient(
                    colors: [.clear, .black.opacity(0.7)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 200)
            }
            .ignoresSafeArea()

            // UI Controls
            VStack {
                // Top: instruction text
                Text("Take a photo to unlock")
                    .font(.delayHeadline)
                    .foregroundStyle(.white)
                    .padding(.top, 60)

                Spacer()

                // Bottom: capture button + cancel
                VStack(spacing: 20) {
                    Button(action: { cancelAction() }) {
                        Text("Cancel")
                            .font(.delayBody)
                            .foregroundStyle(.white.opacity(0.8))
                    }

                    Button(action: { captureAction() }) {
                        ZStack {
                            Circle()
                                .stroke(.white, lineWidth: 4)
                                .frame(width: 72, height: 72)

                            Circle()
                                .fill(.white)
                                .frame(width: 60, height: 60)
                                .scaleEffect(hasCapturing ? 0.85 : 1.0)
                        }
                    }
                    .disabled(hasCapturing)
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            cameraService.checkPermission()
            cameraService.startSession()
        }
        .onDisappear {
            cameraService.stopSession()
        }
    }

    @ViewBuilder
    private var cameraPreview: some View {
        #if targetEnvironment(simulator)
        // Simulator: gray placeholder
        ZStack {
            Color(hex: "1A1A1A")

            VStack(spacing: 12) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.white.opacity(0.3))

                Text("Camera Preview")
                    .font(.delayCaption)
                    .foregroundStyle(.white.opacity(0.3))
            }
        }
        #else
        CameraPreviewView(cameraService: cameraService)
        #endif
    }

    private func captureAction() {
        hasCapturing = true
        cameraService.capturePhoto()

        // Brief delay then trigger the unlock
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.5))
            onCapture()
        }
    }

    private func cancelAction() {
        onCancel()
    }
}

// MARK: - UIKit Camera Preview

struct CameraPreviewView: UIViewRepresentable {
    let cameraService: CameraService

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black

        if let previewLayer = cameraService.previewLayer {
            previewLayer.frame = view.bounds
            view.layer.addSublayer(previewLayer)
        }

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let sublayer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            sublayer.frame = uiView.bounds
        }
    }
}

#Preview {
    CameraOverlay(onCapture: {}, onCancel: {})
}

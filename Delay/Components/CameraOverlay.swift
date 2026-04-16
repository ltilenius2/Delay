import SwiftUI
import AVFoundation

struct CameraOverlay: View {
    let focusName: String
    let onCapture: (UIImage?) -> Void
    let onCancel: () -> Void

    @State private var cameraService = CameraService()
    @State private var hasCapturing = false
    @State private var polaroidCutoutRect: CGRect = .zero

    // Polaroid frame dimensions
    private let photoSize: CGFloat = 330
    private let frameBorder: CGFloat = 16
    private let frameBottomBorder: CGFloat = 58

    private var frameWidth: CGFloat { photoSize + frameBorder * 2 }
    private var frameHeight: CGFloat { photoSize + frameBorder + frameBottomBorder }

    var body: some View {
        ZStack {
            // Single camera preview (full screen) with masked blur overlay
            #if targetEnvironment(simulator)
            Color(hex: "2A2A2A")
                .ignoresSafeArea()
            #else
            CameraPreviewView(
                cameraService: cameraService,
                isSessionRunning: cameraService.isSessionRunning,
                cutoutRect: polaroidCutoutRect
            )
            .ignoresSafeArea()
            #endif

            // Content
            VStack(spacing: 0) {
                topBar

                Spacer()

                polaroidFrame

                Spacer()

                captureButton
                    .padding(.bottom, 50)
            }
        }
        .coordinateSpace(name: "cameraRoot")
        .onPreferenceChange(PolaroidFrameKey.self) { rect in
            polaroidCutoutRect = rect
        }
        .preferredColorScheme(.dark)
        .task {
            await cameraService.checkPermission()
            cameraService.startSession()
        }
        .onDisappear {
            cameraService.stopSession()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button(action: cancelAction) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            Spacer()
            Button { cameraService.flipCamera() } label: {
                Image(systemName: "arrow.triangle.2.circlepath.camera")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
        }
        .overlay {
            Text("Finished \(focusName)")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Polaroid Frame

    private var polaroidFrame: some View {
        VStack(spacing: 0) {
            // Clear window — sharp camera shows through the blur cutout
            #if targetEnvironment(simulator)
            ZStack {
                Color(hex: "1A1A1A")
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.white.opacity(0.3))
                    Text("Camera Preview")
                        .font(.delayFootnote)
                        .foregroundStyle(.white.opacity(0.3))
                }
            }
            .frame(width: photoSize, height: photoSize)
            .padding(.top, frameBorder)
            .padding(.horizontal, frameBorder)
            #else
            Color.clear
                .frame(width: photoSize, height: photoSize)
                .background(
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: PolaroidFrameKey.self,
                            value: geo.frame(in: .named("cameraRoot"))
                        )
                    }
                )
                .padding(.top, frameBorder)
                .padding(.horizontal, frameBorder)
            #endif

            Spacer(minLength: 0)
        }
        .frame(width: frameWidth, height: frameHeight)
        .background(
            PolaroidBorderShape(
                photoSize: photoSize,
                frameBorder: frameBorder
            )
            .fill(.white, style: FillStyle(eoFill: true))
        )
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .shadow(color: .black.opacity(0.3), radius: 20, y: 8)
    }

    // MARK: - Capture Button

    private var captureButton: some View {
        Button(action: captureAction) {
            ZStack {
                Circle()
                    .stroke(.white, lineWidth: 3)
                    .frame(width: 78, height: 78)

                Circle()
                    .fill(.white)
                    .frame(width: 64, height: 64)
                    .scaleEffect(hasCapturing ? 0.85 : 1.0)
            }
            .contentShape(Circle().scale(1.2))
        }
        .disabled(hasCapturing)
    }

    // MARK: - Actions

    private func captureAction() {
        HapticService.impact(.medium)
        hasCapturing = true
        cameraService.capturePhoto()

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.5))
            cameraService.stopSession()
            onCapture(cameraService.capturedImage)
        }
    }

    private func cancelAction() {
        cameraService.stopSession()
        onCancel()
    }
}

// MARK: - Preference Key

private struct PolaroidFrameKey: PreferenceKey {
    static let defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}

// MARK: - Polaroid Border Shape

private struct PolaroidBorderShape: Shape {
    let photoSize: CGFloat
    let frameBorder: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRoundedRect(in: rect, cornerSize: CGSize(width: 4, height: 4))
        path.addRect(CGRect(x: frameBorder, y: frameBorder, width: photoSize, height: photoSize))
        return path
    }
}

// MARK: - UIKit Camera Preview

fileprivate class CameraPreviewUIView: UIView {
    var previewLayer: AVCaptureVideoPreviewLayer? {
        didSet {
            oldValue?.removeFromSuperlayer()
            guard let previewLayer else { return }
            previewLayer.videoGravity = .resizeAspectFill
            previewLayer.frame = bounds
            layer.insertSublayer(previewLayer, at: 0)
        }
    }

    private let blurView: UIVisualEffectView
    private let maskLayer = CAShapeLayer()

    var cutoutRect: CGRect = .zero {
        didSet { updateBlurMask() }
    }

    override init(frame: CGRect) {
        blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        super.init(frame: frame)
        blurView.frame = bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(blurView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateBlurMask() {
        guard cutoutRect != .zero else {
            blurView.layer.mask = nil
            return
        }
        // Offset by safe area because this view ignores it but the
        // SwiftUI coordinate space ("cameraRoot") starts below it.
        let adjusted = cutoutRect.offsetBy(dx: safeAreaInsets.left, dy: safeAreaInsets.top)
        let fullPath = UIBezierPath(rect: bounds)
        fullPath.append(UIBezierPath(rect: adjusted))
        fullPath.usesEvenOddFillRule = true
        maskLayer.path = fullPath.cgPath
        maskLayer.fillRule = .evenOdd
        blurView.layer.mask = maskLayer
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
        maskLayer.frame = bounds
        updateBlurMask()
    }
}

fileprivate struct CameraPreviewView: UIViewRepresentable {
    let cameraService: CameraService
    var isSessionRunning: Bool
    var cutoutRect: CGRect = .zero

    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.backgroundColor = .black
        return view
    }

    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        if let session = cameraService.session, uiView.previewLayer?.session !== session {
            uiView.previewLayer = AVCaptureVideoPreviewLayer(session: session)
        }
        uiView.cutoutRect = cutoutRect
    }
}

#Preview {
    CameraOverlay(focusName: "Reading", onCapture: { _ in }, onCancel: {})
}

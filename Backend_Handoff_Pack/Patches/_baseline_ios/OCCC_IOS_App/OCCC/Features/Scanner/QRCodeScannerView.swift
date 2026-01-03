import SwiftUI
import AVFoundation

// MARK: - QR Code Scanner View
/// A full-screen QR code scanner with Liquid Glass overlay styling.
/// Scans QR codes for event check-in, map locations, and deep links.
struct QRCodeScannerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var translationManager: TranslationManager
    @StateObject private var scannerViewModel = QRCodeScannerViewModel()

    @State private var torchOn = false
    @State private var showResult = false

    var body: some View {
        ZStack {
            // Camera Preview
            QRCodeCameraPreview(session: scannerViewModel.captureSession)
                .ignoresSafeArea()

            // Scanning Overlay
            ScannerOverlayView(isScanning: scannerViewModel.isScanning)

            // Top Bar
            VStack {
                HStack {
                    // Close Button
                    Button {
                        HapticManager.shared.buttonTap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }

                    Spacer()

                    // Torch Toggle
                    Button {
                        HapticManager.shared.buttonTap()
                        torchOn.toggle()
                        scannerViewModel.toggleTorch(torchOn)
                    } label: {
                        Image(systemName: torchOn ? "flashlight.on.fill" : "flashlight.off.fill")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(torchOn ? .yellow : .white)
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }
                .padding()

                Spacer()
            }

            // Bottom Info Panel
            VStack {
                Spacer()

                VStack(spacing: 16) {
                    if let error = scannerViewModel.error {
                        // Error State
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.largeTitle)
                                .foregroundColor(.red)

                            Text(error)
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)

                            if scannerViewModel.permissionDenied {
                                Button {
                                    openSettings()
                                } label: {
                                    Text(translationManager.t("Open Settings"))
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 12)
                                        .background(Color.occcOrange)
                                        .cornerRadius(12)
                                }
                            }
                        }
                    } else if scannerViewModel.isScanning {
                        // Scanning State
                        HStack(spacing: 12) {
                            Image(systemName: "qrcode.viewfinder")
                                .font(.title2)
                                .foregroundColor(.occcOrange)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(translationManager.t("Scanning for QR Code"))
                                    .font(.headline)
                                    .foregroundColor(.white)

                                Text(translationManager.t("Point camera at a QR code"))
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity)
                .modifier(ScannerGlassStyle())
                .padding()
            }

            // Result Sheet
            if showResult, let result = scannerViewModel.scannedResult {
                ScanResultView(result: result) {
                    showResult = false
                    scannerViewModel.resumeScanning()
                } onAction: {
                    showResult = false
                    handleScanResult(result)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onAppear {
            scannerViewModel.startScanning()
        }
        .onDisappear {
            scannerViewModel.stopScanning()
        }
        .onChange(of: scannerViewModel.scannedResult) { result in
            if result != nil {
                HapticManager.shared.success()
                withAnimation(.spring()) {
                    showResult = true
                }
            }
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    private func handleScanResult(_ result: QRScanResult) {
        switch result.type {
        case .url(let url):
            // Handle deep link or open in browser
            if DeepLinkManager.shared.handleURL(url) {
                dismiss()
            } else {
                UIApplication.shared.open(url)
            }

        case .event(let eventId):
            DeepLinkManager.shared.handleURL(URL(string: "occc://event/\(eventId)")!)
            dismiss()

        case .location(let locationId):
            DeepLinkManager.shared.handleURL(URL(string: "occc://map/\(locationId)")!)
            dismiss()

        case .text:
            // Just show the text, already displayed in result view
            break
        }
    }
}

// MARK: - Scanner Glass Style
struct ScannerGlassStyle: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .background(.ultraThinMaterial)
                .glassEffect(.regular)
                .clipShape(RoundedRectangle(cornerRadius: 24))
        } else {
            content
                .background(.ultraThinMaterial)
                .cornerRadius(24)
        }
    }
}

// MARK: - Scanner Overlay View
struct ScannerOverlayView: View {
    let isScanning: Bool
    @State private var animationOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            let scannerSize = min(geometry.size.width, geometry.size.height) * 0.7
            let cornerLength: CGFloat = 30
            let cornerWidth: CGFloat = 4

            ZStack {
                // Dimmed background with cutout
                Rectangle()
                    .fill(Color.black.opacity(0.5))
                    .mask(
                        ZStack {
                            Rectangle()
                            RoundedRectangle(cornerRadius: 20)
                                .frame(width: scannerSize, height: scannerSize)
                                .blendMode(.destinationOut)
                        }
                        .compositingGroup()
                    )

                // Scanner Frame Corners
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.occcOrange, lineWidth: cornerWidth)
                    .frame(width: scannerSize, height: scannerSize)
                    .mask(
                        CornersShape(cornerLength: cornerLength)
                            .frame(width: scannerSize, height: scannerSize)
                    )

                // Scanning Line Animation
                if isScanning {
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.clear, .occcOrange.opacity(0.8), .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: scannerSize - 20, height: 2)
                        .offset(y: animationOffset)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                                animationOffset = scannerSize / 2 - 20
                            }
                        }
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Corners Shape for Scanner Frame
struct CornersShape: Shape {
    let cornerLength: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Top Left
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + cornerLength))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + cornerLength, y: rect.minY))

        // Top Right
        path.move(to: CGPoint(x: rect.maxX - cornerLength, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + cornerLength))

        // Bottom Right
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - cornerLength))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - cornerLength, y: rect.maxY))

        // Bottom Left
        path.move(to: CGPoint(x: rect.minX + cornerLength, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - cornerLength))

        return path
    }
}

// MARK: - Scan Result View
struct ScanResultView: View {
    let result: QRScanResult
    let onDismiss: () -> Void
    let onAction: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 20) {
                // Header
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.15))
                            .frame(width: 50, height: 50)

                        Image(systemName: "checkmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.green)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(translationManager.t("QR Code Detected"))
                            .font(.headline)

                        Text(result.type.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Button {
                        onDismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.secondary)
                            .padding(10)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(Circle())
                    }
                }

                // Content Preview
                VStack(alignment: .leading, spacing: 8) {
                    Text(result.displayContent)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .lineLimit(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)

                // Action Button
                Button {
                    HapticManager.shared.buttonTap()
                    onAction()
                } label: {
                    HStack {
                        Image(systemName: result.type.actionIcon)
                        Text(result.type.actionTitle)
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.occcOrange)
                    .cornerRadius(14)
                }
            }
            .padding(24)
            .background(Color(uiColor: .systemBackground))
            .cornerRadius(28)
            .shadow(color: .black.opacity(0.2), radius: 20, y: -5)
        }
        .ignoresSafeArea()
    }
}

// MARK: - QR Scan Result Model
struct QRScanResult: Equatable {
    let rawValue: String
    let type: QRCodeType

    var displayContent: String {
        switch type {
        case .url(let url):
            return url.absoluteString
        case .event(let id):
            return "Event ID: \(id)"
        case .location(let id):
            return "Location: \(id)"
        case .text:
            return rawValue
        }
    }

    static func == (lhs: QRScanResult, rhs: QRScanResult) -> Bool {
        lhs.rawValue == rhs.rawValue
    }
}

enum QRCodeType: Equatable {
    case url(URL)
    case event(id: String)
    case location(id: String)
    case text

    var displayName: String {
        switch self {
        case .url: return "Web Link"
        case .event: return "Event"
        case .location: return "Map Location"
        case .text: return "Text"
        }
    }

    var actionIcon: String {
        switch self {
        case .url: return "safari"
        case .event: return "calendar"
        case .location: return "map"
        case .text: return "doc.on.clipboard"
        }
    }

    var actionTitle: String {
        switch self {
        case .url: return "Open Link"
        case .event: return "View Event"
        case .location: return "Show on Map"
        case .text: return "Copy Text"
        }
    }
}

// MARK: - QR Code Scanner View Model
@MainActor
class QRCodeScannerViewModel: NSObject, ObservableObject {
    @Published var isScanning = false
    @Published var scannedResult: QRScanResult?
    @Published var error: String?
    @Published var permissionDenied = false

    let captureSession = AVCaptureSession()
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    private let metadataOutput = AVCaptureMetadataOutput()

    override init() {
        super.init()
    }

    func startScanning() {
        Task {
            await checkCameraPermission()
        }
    }

    private func checkCameraPermission() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            await setupCamera()
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            if granted {
                await setupCamera()
            } else {
                error = "Camera access is required to scan QR codes."
                permissionDenied = true
            }
        case .denied, .restricted:
            error = "Camera access is required to scan QR codes. Please enable it in Settings."
            permissionDenied = true
        @unknown default:
            error = "Unable to access camera."
        }
    }

    private func setupCamera() async {
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            error = "No camera available on this device."
            return
        }

        do {
            let videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)

            if captureSession.canAddInput(videoInput) {
                captureSession.addInput(videoInput)
            }

            if captureSession.canAddOutput(metadataOutput) {
                captureSession.addOutput(metadataOutput)
                metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                metadataOutput.metadataObjectTypes = [.qr, .ean13, .ean8, .code128]
            }

            await MainActor.run {
                isScanning = true
            }

            // Start session on background thread
            Task.detached(priority: .userInitiated) {
                self.captureSession.startRunning()
            }
        } catch {
            self.error = "Failed to setup camera: \(error.localizedDescription)"
        }
    }

    func stopScanning() {
        Task.detached(priority: .userInitiated) {
            self.captureSession.stopRunning()
        }
        isScanning = false
    }

    func resumeScanning() {
        scannedResult = nil
        Task.detached(priority: .userInitiated) {
            if !self.captureSession.isRunning {
                self.captureSession.startRunning()
            }
        }
    }

    func toggleTorch(_ on: Bool) {
        guard let device = AVCaptureDevice.default(for: .video),
              device.hasTorch else { return }

        do {
            try device.lockForConfiguration()
            device.torchMode = on ? .on : .off
            device.unlockForConfiguration()
        } catch {
            print("QRCodeScanner: Failed to toggle torch - \(error)")
        }
    }

    private func parseQRCode(_ value: String) -> QRScanResult {
        // Check if it's a URL
        if let url = URL(string: value), url.scheme != nil {
            // Check for OCCC app deep links
            if url.host == "occc.net" || url.host == "www.occc.net" {
                let path = url.path
                if path.contains("/event/") {
                    let eventId = path.replacingOccurrences(of: "/app/event/", with: "")
                    return QRScanResult(rawValue: value, type: .event(id: eventId))
                } else if path.contains("/map/") {
                    let locationId = path.replacingOccurrences(of: "/app/map/", with: "")
                    return QRScanResult(rawValue: value, type: .location(id: locationId))
                }
            }
            return QRScanResult(rawValue: value, type: .url(url))
        }

        // Check for event ID pattern (e.g., "EVENT:12345")
        if value.hasPrefix("EVENT:") {
            let eventId = String(value.dropFirst(6))
            return QRScanResult(rawValue: value, type: .event(id: eventId))
        }

        // Check for location pattern (e.g., "LOC:WA100")
        if value.hasPrefix("LOC:") {
            let locationId = String(value.dropFirst(4))
            return QRScanResult(rawValue: value, type: .location(id: locationId))
        }

        // Default to text
        return QRScanResult(rawValue: value, type: .text)
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate
extension QRCodeScannerViewModel: AVCaptureMetadataOutputObjectsDelegate {
    nonisolated func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard let metadataObject = metadataObjects.first,
              let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject,
              let stringValue = readableObject.stringValue else {
            return
        }

        // Pause scanning while showing result
        captureSession.stopRunning()

        Task { @MainActor in
            scannedResult = parseQRCode(stringValue)
        }
    }
}

// MARK: - Camera Preview UIViewRepresentable
struct QRCodeCameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .black

        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = view.bounds
        view.layer.addSublayer(previewLayer)

        context.coordinator.previewLayer = previewLayer

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.previewLayer?.frame = uiView.bounds
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator {
        var previewLayer: AVCaptureVideoPreviewLayer?
    }
}

// MARK: - Preview
#Preview {
    QRCodeScannerView()
        .environmentObject(TranslationManager())
}

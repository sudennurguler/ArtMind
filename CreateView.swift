import SwiftUI
import AVFoundation
import UIKit

struct CreateView: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedImage: UIImage? = nil
    @State private var showConfirmation = false
    @State private var showGallery = false

    var body: some View {
        ZStack {
            if !showConfirmation {
                FullScreenCameraView(
                    onCapture: { img in
                        selectedImage = img
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            showConfirmation = true
                        }
                    },
                    onGallery: { showGallery = true },
                    onDismiss: { dismiss() }
                )
                .ignoresSafeArea()
            }
        }
        .sheet(isPresented: $showGallery) {
            ImagePickerView(
                sourceType: .photoLibrary,
                onImagePicked: { img in
                    selectedImage = img
                    showGallery = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showConfirmation = true
                    }
                },
                onDismiss: { showGallery = false }
            )
        }
        .fullScreenCover(isPresented: $showConfirmation) {
            if let img = selectedImage {
                PhotoConfirmView(image: img, onCancel: {
                    showConfirmation = false
                    selectedImage = nil
                    dismiss()
                })
            }
        }
    }
}

// MARK: - Tam Ekran Kamera
struct FullScreenCameraView: UIViewControllerRepresentable {
    var onCapture: (UIImage) -> Void
    var onGallery: () -> Void
    var onDismiss: () -> Void

    func makeUIViewController(context: Context) -> FullScreenCameraVC {
        let vc = FullScreenCameraVC()
        vc.onCapture = onCapture
        vc.onGallery = onGallery
        vc.onDismiss = onDismiss
        return vc
    }

    func updateUIViewController(_ uiViewController: FullScreenCameraVC, context: Context) {}
}

class FullScreenCameraVC: UIViewController {
    var onCapture: ((UIImage) -> Void)?
    var onGallery: (() -> Void)?
    var onDismiss: (() -> Void)?

    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var photoOutput = AVCapturePhotoOutput()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupCamera()
        setupUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    func setupCamera() {
        let session = AVCaptureSession()
        session.sessionPreset = .photo

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else { return }

        if session.canAddInput(input) { session.addInput(input) }
        if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.bounds
        view.layer.addSublayer(preview)
        previewLayer = preview
        captureSession = session

        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }
    }

    func setupUI() {
        // Kapat butonu — sol üst
        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeBtn.tintColor = .white
        closeBtn.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        closeBtn.layer.cornerRadius = 22
        closeBtn.frame = CGRect(x: 20, y: 60, width: 44, height: 44)
        closeBtn.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeBtn)

        // Çekim butonu — ortada alt
        let captureBtn = UIButton(type: .custom)
        captureBtn.backgroundColor = .white
        captureBtn.layer.cornerRadius = 38
        captureBtn.layer.borderWidth = 4
        captureBtn.layer.borderColor = UIColor.white.withAlphaComponent(0.5).cgColor
        let screenW = UIScreen.main.bounds.width
        let screenH = UIScreen.main.bounds.height
        captureBtn.frame = CGRect(x: screenW/2 - 38, y: screenH - 130, width: 76, height: 76)

        // Dış halka
        let outerRing = UIView()
        outerRing.backgroundColor = .clear
        outerRing.layer.borderWidth = 3
        outerRing.layer.borderColor = UIColor.white.cgColor
        outerRing.layer.cornerRadius = 46
        outerRing.frame = CGRect(x: screenW/2 - 46, y: screenH - 138, width: 92, height: 92)
        view.addSubview(outerRing)

        captureBtn.addTarget(self, action: #selector(captureTapped), for: .touchUpInside)
        view.addSubview(captureBtn)

        // Galeri butonu — sol alt
        let galleryBtn = UIButton(type: .system)
        galleryBtn.setImage(UIImage(systemName: "photo.on.rectangle.angled"), for: .normal)
        galleryBtn.tintColor = .white
        galleryBtn.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        galleryBtn.layer.cornerRadius = 28
        galleryBtn.frame = CGRect(x: 40, y: screenH - 116, width: 56, height: 56)
        galleryBtn.addTarget(self, action: #selector(galleryTapped), for: .touchUpInside)
        view.addSubview(galleryBtn)

        // Kamera çevir butonu — sağ alt
        let flipBtn = UIButton(type: .system)
        flipBtn.setImage(UIImage(systemName: "arrow.triangle.2.circlepath.camera"), for: .normal)
        flipBtn.tintColor = .white
        flipBtn.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        flipBtn.layer.cornerRadius = 28
        flipBtn.frame = CGRect(x: screenW - 96, y: screenH - 116, width: 56, height: 56)
        flipBtn.addTarget(self, action: #selector(flipCamera), for: .touchUpInside)
        view.addSubview(flipBtn)
    }

    @objc func closeTapped() { onDismiss?() }
    @objc func galleryTapped() { onGallery?() }

    @objc func captureTapped() {
        let settings = AVCapturePhotoSettings()
        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    @objc func flipCamera() {
        guard let session = captureSession else { return }
        session.beginConfiguration()
        guard let currentInput = session.inputs.first as? AVCaptureDeviceInput else { return }
        session.removeInput(currentInput)
        let newPosition: AVCaptureDevice.Position = currentInput.device.position == .back ? .front : .back
        guard let newDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: newPosition),
              let newInput = try? AVCaptureDeviceInput(device: newDevice) else { return }
        if session.canAddInput(newInput) { session.addInput(newInput) }
        session.commitConfiguration()
    }
}

extension FullScreenCameraVC: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let img = UIImage(data: data) else { return }
        DispatchQueue.main.async {
            self.onCapture?(img)
        }
    }
}

// MARK: - Galeri Picker
struct ImagePickerView: UIViewControllerRepresentable {
    var sourceType: UIImagePickerController.SourceType
    var onImagePicked: (UIImage) -> Void
    var onDismiss: () -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePickerView
        init(_ parent: ImagePickerView) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage { parent.onImagePicked(img) }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.onDismiss()
        }
    }
}

import UIKit
import AVFoundation
import MobileCoreServices

protocol CameraViewControllerDelegate: AnyObject {
    func cameraViewController(_ controller: CameraViewController, didFinishRecordingVideos videoURLs: [URL])
}
enum FlashMode {
    case on
    case off
    case auto
}
class CameraViewController: UIViewController, GallaryViewControllerDelegate,
                            AVCaptureFileOutputRecordingDelegate {
    
    private var appDelegate: AppDelegate {
            return UIApplication.shared.delegate as! AppDelegate
        }
    
    weak var delegate: CameraViewControllerDelegate?
    var currentFlashMode: FlashMode = .on
    var imgArr: [UIImage] = []
    var recordedVideos: [URL] = []
    @IBOutlet weak var lblBack: UIView!
    @IBOutlet weak var btnBack: UIButton!
    @IBOutlet weak var flashimgView: UIImageView!
    @IBOutlet weak var btnReload: UIImageView!
    @IBOutlet weak var btnimageView: UIImageView!
    @IBOutlet weak var photoTappedImage: UIButton!
    @IBOutlet weak var btnVideo: UIButton!
    @IBOutlet weak var btnPhoto: UIButton!
    @IBOutlet weak var optionView: UIStackView!
    @IBOutlet weak var cameraView: UIView!
    @IBOutlet weak var lblTimer: UILabel!
    
    @IBOutlet weak var cameralayerView: UIView!
    
    var isCapturingPhoto = false
    var defaultCamera : Bool = true
    var ciContext: CIContext!
    var movieOutput: AVCaptureMovieFileOutput?
    let captureSession = AVCaptureSession()
    var videoandImageReview = UIImagePickerController()
    var isRecording = false
    var isPaused = false
    var btnTap: Bool = true
    var flashon: Bool = true
    var recordingDuration: Int = 0
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?
    var isPlaying: Bool = false
    var backCamera: AVCaptureDevice?
    var frontCamera: AVCaptureDevice?
    var currentCamera: AVCaptureDevice?
    var photoOutput: AVCapturePhotoOutput?
    var cameraPreviewLayer: AVCaptureVideoPreviewLayer?
    var videoURL: URL?
    var recordingTimer: Timer?
    var recorderdURL: URL?
    var videoDevice: AVCaptureDevice?
    var videoSegments: [URL] = []
    var didPauseDuringRecording: Bool = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)
        setupGesture()
        setupReloadButtonGesture()
        setupDevice()
        setUpCaptureSession()
        configureSessionInputsAndOutputs()
        setupPreviewLayerDisplay()
        startRunningCaptureSession()
        imgArr = appDelegate.imgArr1
//        receivedVideoURLs1 = recordedVideos1
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        
        imgArr.removeAll()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        btnimageView.image = appDelegate.btnImageView1 ?? UIImage(named: "gallary")
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func setupDevice() {
        let deviceDiscoverySession =
        AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInWideAngleCamera],
                                         mediaType: .video, position: .unspecified)
        let devices = deviceDiscoverySession.devices
        for device in devices {
            if device.position == AVCaptureDevice.Position.back {
                backCamera = device
            } else if device.position == AVCaptureDevice.Position.front {
                frontCamera = device
            }
        }
        currentCamera = backCamera
    }
    
    func setUpCaptureSession() {
        captureSession.sessionPreset = AVCaptureSession.Preset.high
    }
    
    func configureSessionInputsAndOutputs() {
        captureSession.beginConfiguration()
        
        for input in captureSession.inputs {
            captureSession.removeInput(input)
        }
        for output in captureSession.outputs {
            captureSession.removeOutput(output)
        }
        
        do {
            guard let currentCamera = currentCamera else {
                print("Current camera is nil, cannot configure session inputs/outputs.")
                captureSession.commitConfiguration()
                return
            }
            
            let captureDeviceInput = try AVCaptureDeviceInput(device: currentCamera)
            if captureSession.canAddInput(captureDeviceInput) {
                captureSession.addInput(captureDeviceInput)
            } else {
                print("Failed to add video input.")
                captureSession.commitConfiguration()
                return
            }
            
            if let audioDevice = AVCaptureDevice.default(for: .audio) {
                do {
                    let audioInput = try AVCaptureDeviceInput(device: audioDevice)
                    if captureSession.canAddInput(audioInput) {
                        captureSession.addInput(audioInput)
                    } else {
                        print("Failed to add audio input to capture session.")
                    }
                } catch {
                    print("Could not create audio device input: \(error.localizedDescription)")
                }
            } else {
                print("No default audio device found.")
            }
            
            photoOutput = AVCapturePhotoOutput()
            if captureSession.canAddOutput(photoOutput!) {
                captureSession.addOutput(photoOutput!)
            } else {
                print("Failed to add photo output.")
            }
            
            movieOutput = AVCaptureMovieFileOutput()
            if captureSession.canAddOutput(movieOutput!) {
                captureSession.addOutput(movieOutput!)
            } else {
                print("Failed to add movie output.")
            }
            movieOutput?.connections.first?.videoOrientation = .portrait
            movieOutput?.connections.first?.isVideoMirrored = currentCamera == frontCamera
            
        } catch {
            print("Error configuring session inputs or outputs: \(error.localizedDescription)")
        }
        
        captureSession.commitConfiguration()
    }
    
    func setupPreviewLayerDisplay() {
        if cameraPreviewLayer == nil {
            cameraPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
            cameraPreviewLayer?.videoGravity = .resize
            cameralayerView.layer.addSublayer(cameraPreviewLayer!)
        }
        cameraPreviewLayer?.frame = cameralayerView.bounds
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        cameraPreviewLayer?.frame = cameralayerView.bounds

    }
    func startRunningCaptureSession() {
        view.bringSubviewToFront(lblBack)
        view.bringSubviewToFront(optionView)
        view.bringSubviewToFront(cameraView)
        view.bringSubviewToFront(lblTimer)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession.startRunning()
        }
    }
    
    @IBAction func btnDefaultCamera(_ sender: UIButton) {
        if defaultCamera{
                let imagePicker = UIImagePickerController()
                imagePicker.delegate = self
                imagePicker.sourceType = .camera
                imagePicker.mediaTypes = [UTType.image.identifier]
                imagePicker.allowsEditing = false
                imagePicker.videoQuality = .typeHigh
                imagePicker.showsCameraControls = true
                present(imagePicker, animated: true, completion: nil)
        }
        else{
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                let imagePicker = UIImagePickerController()
                imagePicker.delegate = self
                imagePicker.sourceType = .camera
                imagePicker.mediaTypes = [UTType.movie.identifier]
                imagePicker.cameraCaptureMode = .video
                imagePicker.videoQuality = .typeHigh
                imagePicker.showsCameraControls = true
                imagePicker.allowsEditing = false
                present(imagePicker, animated: true, completion: nil)
            } else {
                print("Camera not available or not supported on this device.")
                
                let alert = UIAlertController(title: "Camera Unavailable",
                                              message: "This device does not support camera functionality.",
                                              preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
            }

        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let mediaType = info[.mediaType] as? String {
            if mediaType == UTType.image.identifier {
                if let ogImage = info[.originalImage] as? UIImage {
                    appDelegate.btnImageView1 = ogImage
                    btnimageView.image = appDelegate.btnImageView1
                    appDelegate.imgArr1.append(ogImage)
                    UIImageWriteToSavedPhotosAlbum(ogImage, nil, nil, nil)
                }
                
            } else if mediaType == UTType.movie.identifier {
                if let videoURL = info[.mediaURL] as? URL {
//                    recordedVideos.append(videoURL)
                    appDelegate.recordedVideos1.append(videoURL)
                    print("Video URL = ",videoURL)
                    UISaveVideoAtPathToSavedPhotosAlbum(videoURL.path, nil,nil, nil)
                }
            }
        }
        picker.dismiss(animated: true)
    }
    
    @IBAction func btnCameraTapped(_ sender: UIButton) {
        print("BtnCamera tapped (Photo Mode)")
            if !btnTap && (isRecording || isPaused) {
                if isRecording {
                    movieOutput?.stopRecording()
                }
                if !videoSegments.isEmpty {
                    mergeVideoSegments()
                }
                isRecording = false
                isPaused = false
                stopTimer()
                if let device = currentCamera, device.hasTorch && device.isTorchAvailable {
                    do {
                        try device.lockForConfiguration()
                        if device.torchMode == .on {
                            device.torchMode = .off
                        }
                        device.unlockForConfiguration()
                        flashimgView.image = UIImage(named: "flash")
                        currentFlashMode = .on
                    } catch {
                        print("Error turning off torch when switching to photo mode: \(error)")
                    }
                }
            }
            
                    
            defaultCamera = true
            photoTappedImage.setImage(UIImage(systemName: "circle.inset.filled"), for: .normal)
            photoTappedImage.tintColor = .white
            btnPhoto.tintColor = .yellow
            btnVideo.tintColor = .white
            btnTap = true
            lblTimer.isHidden = true
            btnReload.image = (UIImage(named: "cameraRotate"))
            didPauseDuringRecording = false
        
    }
    
    @IBAction func btnVideoTapped(_ sender: UIButton) {
        print("btnVideo tapped")
            if btnTap {
                photoTappedImage.setImage(UIImage(systemName: "circle.fill"), for: .normal)
                photoTappedImage.tintColor = .red
                btnVideo.tintColor = .yellow
                btnPhoto.tintColor = .white
                btnTap = false
                
                //            if let device = currentCamera, device.hasTorch && device.isTorchAvailable {
                //                do {
                //                    try device.lockForConfiguration()
                //                    if device.torchMode == .on {
                //                        device.torchMode = .off
                //                    }
                //                    device.unlockForConfiguration()
                //                    flashimgView.image = UIImage(named: "flash")
                //                    currentFlashMode = .on
                //                } catch {
                //                    print("Error turning off torch when entering video mode: \(error)")
                //                }
                //            }
                defaultCamera = false
                lblTimer.isHidden = true
                btnReload.image = UIImage(named: "cameraRotate")
                isRecording = false
                isPaused = false
                stopTimer()
                videoSegments.removeAll()
                didPauseDuringRecording = false
            }
        
    }
    
    @IBAction func btnTapped(_ sender: UIButton) {
        if btnTap {
            if isCapturingPhoto{
                print("Photo already in capture mode")
                return
            }
            isCapturingPhoto = true
            photoTappedImage.isEnabled = false
            
            if let photoOutput = photoOutput {
                let photoSettings = AVCapturePhotoSettings(format:
                                                            [AVVideoCodecKey: AVVideoCodecType.jpeg])
                photoSettings.isHighResolutionPhotoEnabled = true
                switch currentFlashMode {
                case .on:
                    photoSettings.flashMode = .on
                case .off:
                    photoSettings.flashMode = .off
                case .auto:
                    photoSettings.flashMode = .auto
                }
                photoOutput.isHighResolutionCaptureEnabled = true
                photoOutput.capturePhoto(with: photoSettings, delegate: self)
            } else {
                print("photoOutput is nil, cannot capture photo.")
            }
        } else {
            handleVideoRecording()
        }
    }
    
    func handleVideoRecording() {
        guard let device = currentCamera else {
            print("Current camera not available for recording.")
            return
        }
        do {
            try device.lockForConfiguration()
            
            if !isRecording {
                if device.hasTorch && device.isTorchAvailable {
                    switch currentFlashMode {
                    case .on:
                        device.torchMode = .on
                    case .off:
                        device.torchMode = .off
                    case .auto:
                        device.torchMode = .auto
                    }
                }
                
                photoTappedImage.setImage(UIImage(systemName: "stop.circle"), for: .normal)
                lblTimer.isHidden = false
                
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyyMMdd_HHmmss"
                let fileName = "output_\(formatter.string(from: Date())).mov"
                let outputPath = NSTemporaryDirectory().appending(fileName)
                let outputFileURL = URL(fileURLWithPath: outputPath)
                
                if FileManager.default.fileExists(atPath: outputFileURL.path) {
                    try? FileManager.default.removeItem(at: outputFileURL)
                }
                
                movieOutput?.startRecording(to: outputFileURL, recordingDelegate: self)
                isRecording = true
                isPaused = false
                startTimer()
                btnReload.image = UIImage(named: "pause")
                didPauseDuringRecording = false
                
            } else {
                print("Recording stop initiated from main button.")
                movieOutput?.stopRecording()
                photoTappedImage.setImage(UIImage(systemName: "circle.fill"), for: .normal)
                photoTappedImage.tintColor = .red
                isRecording = false
                isPaused = false
                stopTimer()
                
                if device.hasTorch && device.isTorchAvailable && device.torchMode == .on {
                    device.torchMode = .off
                }
                
                btnReload.image = UIImage(named: "cameraRotate")
            }
            device.unlockForConfiguration()
        } catch {
            print("Torch configuration failed: \(error)")
        }
    }
    

    @IBAction func btnFlash(_ sender: UIButton) {
        switch currentFlashMode {
        case .on:
            print("flash button off")
            flashimgView.image = UIImage(named: "flash-off")
            currentFlashMode = .off
            if !btnTap && isRecording {
                if let device = currentCamera, device.hasTorch && device.isTorchAvailable {
                    do {
                        try device.lockForConfiguration()
                        if device.torchMode == .on {
                            device.torchMode = .off
                        }
                        device.unlockForConfiguration()
                    } catch {
                        print("Error turning off torch during recording: \(error)")
                    }
                }
            }
        case .off:
            print("flash auto")
            flashimgView.image = UIImage(named: "autoFlash")
            currentFlashMode = .auto
            
            if !btnTap && isRecording {
                if let device = currentCamera, device.hasTorch && device.isTorchAvailable {
                    do {
                        try device.lockForConfiguration()
                        if device.torchMode == .on {
                            device.torchMode = .off
                        }
                        device.unlockForConfiguration()
                    } catch {
                        print("Error setting torch to off for auto mode during recording: \(error)")
                    }
                }
            }
        case .auto:
            print("flash button on")
            flashimgView.image = UIImage(named: "flash")
            currentFlashMode = .on
            if !btnTap && isRecording {
                if let device = currentCamera, device.hasTorch && device.isTorchAvailable {
                    do {
                        try device.lockForConfiguration()
                        try device.setTorchModeOn(level: AVCaptureDevice.maxAvailableTorchLevel)
                        device.unlockForConfiguration()
                    } catch {
                        print("Error turning on torch during recording: \(error)")
                    }
                }
            }
        }
    }
    
    @objc func handleReloadButtonTap() {
        print("Rotate/Pause/Play button tapped")
        
        if btnTap || (!isRecording && videoSegments.isEmpty) {
            let previousCamera = currentCamera
            currentCamera = (currentCamera?.position == .back) ? frontCamera : backCamera
            
            if previousCamera != currentCamera {
                if isRecording {
                    movieOutput?.stopRecording()
                    isRecording = false
                    isPaused = false
                    stopTimer()
                    print("Recording stopped due to camera rotation.")
                } else if !videoSegments.isEmpty {
                    print("Merging previous segments due to camera rotation.")
                    mergeVideoSegments()
                }
                
                configureSessionInputsAndOutputs()
                print("Camera rotated to \(currentCamera?.position == .back ? "back" : "front") camera.")
                
                if !btnTap {
                    btnReload.image = UIImage(named: "cameraRotate")
                    lblTimer.isHidden = true
                    recordingDuration = 0
                    lblTimer.text = "00:00"
                    didPauseDuringRecording = false
                }
            } else {
                print("Camera not rotated as it's already the selected camera or no action in current state.")
            }
        } else if !btnTap && isRecording {
            if isPaused {
                // RESUME Recording
                isPaused = false
                btnReload.image = UIImage(named: "pause")
                
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyyMMdd_HHmmss"
                let fileName = "output_\(formatter.string(from:Date()))_segment.mov"
                let outputPath = NSTemporaryDirectory().appending(fileName)
                let outputFileURL = URL(fileURLWithPath: outputPath)
                
                if FileManager.default.fileExists(atPath: outputFileURL.path) {
                    try? FileManager.default.removeItem(at: outputFileURL)
                }
                
                movieOutput?.startRecording(to: outputFileURL, recordingDelegate: self)
                startTimer()
                print("Recording resumed.")
            } else {
                // PAUSE Recording
                isPaused = true
                didPauseDuringRecording = true
                pauseTimer()
                movieOutput?.stopRecording()
                btnReload.image = UIImage(named: "play")
                print("Recording paused.")
            }
        }
    }
    
    // MARK: - Timer Management
    
    func startTimer() {
        lblTimer.isHidden = false
        if recordingTimer == nil {
            recordingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats:
                                                    true) { [weak self]_ in
                guard let self = self else { return }
                self.recordingDuration += 1
                let minutes = String(format: "%02d", self.recordingDuration / 60)
                let seconds = String(format: "%02d", self.recordingDuration % 60)
                self.lblTimer.text = "\(minutes):\(seconds)"
            }
        }
    }
    
    func pauseTimer() {
        recordingTimer?.invalidate()
        recordingTimer = nil
    }
    
    func stopTimer() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        lblTimer.isHidden = true
        recordingDuration = 0
        lblTimer.text = "00:00"
    }
    
    // MARK: - Video Playback (If applicable, not directly related to recording issue)
    
    func stopVideoPlayback() {
        player?.pause()
        playerLayer?.removeFromSuperlayer()
        player = nil
        playerLayer = nil
        isPlaying = false
        btnReload.image = (UIImage(named: "cameraRotate"))
        lblTimer.isHidden = true
    }
    
    // MARK: - Image Handling
    
    func didSaveImage(_ image: UIImage) {
        btnimageView.image = image
        imgArr.append(image)
        appDelegate.imgArr1 = imgArr
    }
    func normalizedRotatedImage(_ image: UIImage) -> UIImage {
        guard let cgImage = image.cgImage else { return image }

        let orientation = image.imageOrientation
        let isPortrait = orientation == .left || orientation == .leftMirrored || orientation == .right || orientation == .rightMirrored

        let width = image.size.width
        let height = image.size.height

        let newSize = isPortrait ? CGSize(width: height, height: width) : CGSize(width: width, height: height)

        UIGraphicsBeginImageContextWithOptions(newSize, false, image.scale)
        let context = UIGraphicsGetCurrentContext()

        // Rotate context
        switch orientation {
        case .right:
            context?.rotate(by: .pi / 2)
            context?.translateBy(x: 0, y: -height)
        case .left:
            context?.rotate(by: -.pi / 2)
            context?.translateBy(x: -width, y: 0)
        case .down:
            context?.rotate(by: .pi)
            context?.translateBy(x: -width, y: -height)
        default:
            break
        }

        context?.draw(cgImage, in: CGRect(origin: .zero, size: CGSize(width: width, height: height)))
        let rotatedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return rotatedImage ?? image
    }
}

extension UIImage {
    func fixedOrientation() -> UIImage {
        if imageOrientation == .up {
            return self
        }
        
        var transform: CGAffineTransform = .identity
        
        switch imageOrientation {
        case .down, .downMirrored:
            transform = transform.translatedBy(x: size.width, y: size.height)
            transform = transform.rotated(by: .pi)
        case .left, .leftMirrored:
            transform = transform.translatedBy(x: size.width, y: 0)
            transform = transform.rotated(by: .pi / 2)
        case .right, .rightMirrored:
            transform = transform.translatedBy(x: 0, y: size.height)
            transform = transform.rotated(by: -.pi / 2)
        default:
            break
        }
        
        switch imageOrientation {
        case .upMirrored, .downMirrored:
            transform = transform.translatedBy(x: size.width, y: 0)
            transform = transform.scaledBy(x: -1, y: 1)
        case .leftMirrored, .rightMirrored:
            transform = transform.translatedBy(x: size.height, y: 0)
            transform = transform.scaledBy(x: -1, y: 1)
        default:
            break
        }
        
        guard let cgImage = cgImage, let colorSpace = cgImage.colorSpace else { return self }
        
        let context = CGContext(data: nil,
                                width: Int(size.width),
                                height: Int(size.height),
                                bitsPerComponent: cgImage.bitsPerComponent,
                                bytesPerRow: 0,
                                space: colorSpace,
                                bitmapInfo: cgImage.bitmapInfo.rawValue)
        
        context?.concatenate(transform)
        
        switch imageOrientation {
        case .left, .leftMirrored, .right, .rightMirrored:
            context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: size.height, height: size.width))
        default:
            context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: size.width, height: size.height))
        }
        
        guard let newCGImage = context?.makeImage() else { return self }
        return UIImage(cgImage: newCGImage, scale: scale, orientation: .up)
    }
    
    func rotatedToPortraitFromLandscapeLeft() -> UIImage? {
            guard let cgImage = self.cgImage else { return nil }

            let rotatedSize = CGSize(width: self.size.height, height: self.size.width)
            UIGraphicsBeginImageContextWithOptions(rotatedSize, false, self.scale)
            guard let context = UIGraphicsGetCurrentContext() else { return nil }

            // Move origin to center
            context.translateBy(x: rotatedSize.width / 2, y: rotatedSize.height / 2)
            // Rotate 90 degrees (π/2 radians)
            context.rotate(by: .pi / 2)
            // Draw the image centered
            context.draw(cgImage, in: CGRect(x: -self.size.width / 2,
                                             y: -self.size.height / 2,
                                             width: self.size.width,
                                             height: self.size.height))

            let rotatedImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            return rotatedImage
        }

    func rotatePortraitToLandscapeLeftWithBlackBars() -> UIImage? {
            guard let cgImage = self.cgImage else { return nil }

            let originalPortraitSize = CGSize(width: cgImage.width, height: cgImage.height)
            let landscapeCanvasSize = CGSize(width: originalPortraitSize.height, height: originalPortraitSize.width)

            // Begin image context with landscape size
            UIGraphicsBeginImageContextWithOptions(landscapeCanvasSize, false, self.scale)
            guard let context = UIGraphicsGetCurrentContext() else { return nil }

            // Fill background with black
            context.setFillColor(UIColor.black.cgColor)
            context.fill(CGRect(origin: .zero, size: landscapeCanvasSize))

            // Move origin to center of canvas
            context.translateBy(x: landscapeCanvasSize.width / 2, y: landscapeCanvasSize.height / 2)
            // Rotate image counter-clockwise (portrait → landscape left)
            context.rotate(by: -.pi / 2)
            // Flip image vertically to match UIKit coordinates
            context.scaleBy(x: 1.0, y: -1.0)

            // Draw original portrait image centered
            context.draw(cgImage, in: CGRect(x: -originalPortraitSize.width / 2,
                                             y: -originalPortraitSize.height / 2,
                                             width: originalPortraitSize.width,
                                             height: originalPortraitSize.height))

            // Get final image
            let rotatedImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()

            return rotatedImage
        }
    func rotated(by radians: CGFloat) -> UIImage? {
            var newSize = CGRect(origin: CGPoint.zero, size: size)
                .applying(CGAffineTransform(rotationAngle: radians)).size
            newSize.width = floor(newSize.width)
            newSize.height = floor(newSize.height)

            UIGraphicsBeginImageContextWithOptions(newSize, false, scale)
            guard let context = UIGraphicsGetCurrentContext() else { return nil }

            // Move origin to middle
            context.translateBy(x: newSize.width/2, y: newSize.height/2)
            // Rotate context
            context.rotate(by: radians)
            // Draw the image at its center
            draw(in: CGRect(x: -size.width/2, y: -size.height/2,
                            width: size.width, height: size.height))
            let rotatedImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            return rotatedImage
        }
}
extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        DispatchQueue.main.async {
            self.present(alert, animated: true)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        defer {
                isCapturingPhoto = false
                photoTappedImage.isEnabled = true
            }
        
        if let error = error as NSError? {
                print("Error capturing photo: \(error.localizedDescription)")
                
                if error.domain == NSPOSIXErrorDomain && error.code == ENOSPC {
                    showAlert(title: "Storage Full", message: "There is not enough space to save the photo. Please free up some storage.")
                }
                return
            }
        guard let imageData = photo.fileDataRepresentation() else {
            print("Failed to get image data from AVCapturePhoto.")
            return
        }
        var capturedImage = UIImage(data: imageData)

        if let image = capturedImage, currentCamera == frontCamera {
            if let ciImage = CIImage(data: imageData) {
                let context = CIContext(options: nil)
                if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
                    capturedImage = UIImage(cgImage: cgImage, scale: image.scale, orientation: .leftMirrored)
                }
            }
        }

        guard let finalImage = capturedImage else {
            print("Failed to create final UIImage after processing.")
            return
        }

//        let fixedImage: UIImage
//        if finalImage.imageOrientation == .up {
//            fixedImage = finalImage
//
//        } else {
//            if let cgImage = finalImage.cgImage {
//                fixedImage = UIImage(cgImage: cgImage, scale: finalImage.scale, orientation: .up)
//            } else {
//                fixedImage = finalImage
//            }
//        }
        
//        let fixedImage : UIImage?
//      
//        fixedImage = finalImage.rotated(by: .pi / 2) // 90 degrees
    

//        var fixedImage = finalImage.rotatePortraitToLandscapeLeftWithBlackBars()
//
//        let deviceOrientation = UIDevice.current.orientation
//
//        switch deviceOrientation {
//        case .landscapeLeft:
//            fixedImage = fixedImage!.rotatedToPortraitFromLandscapeLeft()!
//            print("User turned device to the LEFT (home button on the RIGHT)")
//
//        case .landscapeRight:
//            fixedImage = fixedImage!.rotatedToPortraitFromLandscapeLeft()!
//            print("User turned device to the RIGHT (home button on the LEFT)")
//
//        case .portrait:
//            print("Portrait")
//
//        case .portraitUpsideDown:
//            print("Upside down")
//
//        default:
//            print("Unknown or face up/down")
//        }

        UIImageWriteToSavedPhotosAlbum(finalImage, nil, nil, nil)
        print("Photo captured successfully and saved to album!")

        appDelegate.btnImageView1 = finalImage
        btnimageView.image = appDelegate.btnImageView1
        appDelegate.imgArr1.append(finalImage)
    }
    
    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo
                    outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        
        if let error = error {
            print("Error recording video: \(error.localizedDescription)")
            
            if let nsError = error as NSError?, nsError.domain ==
                    AVFoundationErrorDomain && nsError.code == -11807 {
                
                if let underlyingError = nsError.userInfo[NSUnderlyingErrorKey] as?
                        NSError, underlyingError.domain == NSOSStatusErrorDomain,
                    underlyingError.code == -16411 {
                    DispatchQueue.main.async {
                        let alert = UIAlertController(title: "Storage Full", message: "There isn't enough free space on your device to continue recording. Please free up some space and try again.", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler:
                                                        nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                } else {
                    
                    DispatchQueue.main.async {
                        let alert = UIAlertController(title: "Recording Error", message:
                                                        "Video recording stopped unexpectedly: \(error.localizedDescription)",
                                                        preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler:
                                                        nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    let alert = UIAlertController(title: "Recording Error", message: "An unexpected error occurred during recording: \(error.localizedDescription)",
                                                    preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default, handler:
                                                    nil))
                    self.present(alert, animated: true, completion: nil)
                }
            }
            
            
            if let index = videoSegments.firstIndex(of: outputFileURL) {
                videoSegments.remove(at: index)
            }
            
            if !isRecording && !isPaused {
                if !videoSegments.isEmpty {
                    print("Error occurred, and recording explicitly stopped. Attempting to merge existing segments.")
                    mergeVideoSegments()
                } else {
                    print("Error occurred, no segments to merge.")
                }
                isRecording = false
                isPaused = false
                stopTimer()
                btnReload.image = UIImage(named: "cameraRotate")
                didPauseDuringRecording = false
            }
            return
        }
        
        print("Video segment recorded to: \(outputFileURL.lastPathComponent)")
        videoSegments.append(outputFileURL)
        print("Segment added to array for merging. Total segments: \(videoSegments.count)")
        
        if !isRecording && !isPaused {
            print("Recording explicitly stopped. Initiating merge.")
            mergeVideoSegments()
        } else if isPaused {
            print("Recording paused. Waiting for next segment or final stop.")
        } else {
            print("Continuous recording segment finished. Not merging yet (still recording).")
        }
    }
    
}

extension CameraViewController {
    func mergeVideoSegments() {
        guard !videoSegments.isEmpty else {
            print("No video segments to merge. (Guard)")
            return
        }
        print("Attempting to merge \(videoSegments.count) video segments...")
        let composition = AVMutableComposition()
        let videoComposition = AVMutableVideoComposition()
        var instructions: [AVMutableVideoCompositionInstruction] = []
        var currentTime = CMTime.zero
        let dispatchGroup = DispatchGroup()
        var assetsToMerge: [AVURLAsset] = []
        var cropRect = CGRect()
        
        for url in videoSegments {
            let asset = AVURLAsset(url: url)
            assetsToMerge.append(asset)
            dispatchGroup.enter()
            asset.loadValuesAsynchronously(forKeys: ["tracks", "duration"]) {
                defer { dispatchGroup.leave() }
                var error: NSError?
                let tracksStatus = asset.statusOfValue(forKey: "tracks", error: &error)
                let durationStatus = asset.statusOfValue(forKey: "duration", error:&error)
                
                if tracksStatus == .failed ||
                    durationStatus == .failed {
                    print("Failed to load tracks/duration for asset at \(url.lastPathComponent): \(error?.localizedDescription ?? "Unknown error")")
                } else if tracksStatus == .loaded && durationStatus == .loaded {
                    print("Successfully loaded tracks/duration for asset at \(url.lastPathComponent).")
                }
            }
        }
        dispatchGroup.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            let validAssetsToMerge = assetsToMerge.filter { asset in let tracksLoaded = asset.statusOfValue(forKey: "tracks", error: nil) == .loaded
                let durationLoaded = asset.statusOfValue(forKey: "duration", error: nil) == .loaded
                
                if !tracksLoaded || !durationLoaded {
                    print("Skipping asset at \(asset.url.lastPathComponent) due to failed loading.")
                }
                return tracksLoaded && durationLoaded
            }
            guard !validAssetsToMerge.isEmpty else {
                print("No valid assets to merge after loading. Cannot merge.")
                self.videoSegments.forEach { url in
                    do {
                        try FileManager.default.removeItem(at: url)
                    } catch {
                        print("Error deleting problematic temporary segment file: \(error.localizedDescription)")
                    }
                }
                self.videoSegments.removeAll()
                self.didPauseDuringRecording = false
                return
            }
            guard let compositionVideoTrack =
                    composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
                  let compositionAudioTrack =
                    composition.addMutableTrack(withMediaType: .audio, preferredTrackID:kCMPersistentTrackID_Invalid)
            else {
                print("Failed to create mutable composition tracks.")
                
                self.videoSegments.forEach { url in
                    try? FileManager.default.removeItem(at: url)
                }
                self.videoSegments.removeAll()
                self.didPauseDuringRecording = false
                return
            }
            var maxNaturalSize = CGSize.zero
            for asset in validAssetsToMerge {
                
                if
                    let assetVideoTrack = asset.tracks(withMediaType: .video).first {
                    do {
                        let timeRange = CMTimeRangeMake(start: .zero, duration:assetVideoTrack.timeRange.duration)
                        try compositionVideoTrack.insertTimeRange(timeRange, of:assetVideoTrack, at: currentTime)
                        let instruction = AVMutableVideoCompositionInstruction()
                        instruction.timeRange = CMTimeRangeMake(start: currentTime,duration: assetVideoTrack.timeRange.duration)
                        let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack:compositionVideoTrack)
                        
                        var transform = assetVideoTrack.preferredTransform
                        let videoSize = assetVideoTrack.naturalSize
                        let transformedSize = videoSize.applying(transform)
                        let finalVideoSize = CGSize(width: abs(transformedSize.width),
                                                    height: abs(transformedSize.height))
                        transform.tx -= cropRect.minX
                        transform.ty -= cropRect.minY
                        
                        let isFrontCamera = transform.a == -1.0
                        if isFrontCamera {
                            transform = transform.concatenating(CGAffineTransform(scaleX: -1, y: 1))
                            transform = transform.concatenating(CGAffineTransform(translationX: cropRect.size.width, y: 0))
                        }
                        layerInstruction.setTransform(transform, at: CMTime.zero)
                        
                        if maxNaturalSize == .zero {
                            maxNaturalSize = finalVideoSize
                        } else {
                            maxNaturalSize.width = max(maxNaturalSize.width,finalVideoSize.width)
                            maxNaturalSize.height = max(maxNaturalSize.height,finalVideoSize.height)
                        }
                        layerInstruction.setTransform(transform, at: currentTime)
                        instruction.layerInstructions = [layerInstruction]
                        instructions.append(instruction)
                    } catch {
                        print("Error inserting video track from \(asset.url.lastPathComponent): \(error.localizedDescription)")
                    }
                } else {
                    print("No video track found for asset at \(asset.url.lastPathComponent).")
                    
                }
                
                if
                    let assetAudioTrack = asset.tracks(withMediaType: .audio).first {
                    do {
                        try
                            compositionAudioTrack.insertTimeRange(CMTimeRangeMake(start: .zero,
                                                                                  duration: assetAudioTrack.timeRange.duration), of: assetAudioTrack, at:
                                                                                    currentTime)
                    } catch {
                        print("Error inserting audio track from \(asset.url.lastPathComponent): \(error.localizedDescription)")
                    }
                } else {
                    print("No audio track found for asset at \(asset.url.lastPathComponent).")
                }
                currentTime = CMTimeAdd(currentTime, asset.duration)
            }
            
            if
                !instructions.isEmpty {
                videoComposition.instructions = instructions
                videoComposition.renderSize = maxNaturalSize
                videoComposition.frameDuration = CMTimeMake(value: 1, timescale:
                                                                30)
                print("Video composition created with render size: \(videoComposition.renderSize) and \(videoComposition.instructions.count) instructions.")
            } else {
                print("No instructions generated, something went wrong with track processing. Cannot merge.")
                self.videoSegments.forEach { url in
                    try?
                        FileManager.default.removeItem(at: url)
                }
                self.videoSegments.removeAll()
                self.didPauseDuringRecording = false
                return
            }
            guard let exportSession = AVAssetExportSession(asset: composition,
                                                            presetName: AVAssetExportPresetHighestQuality) else {
                print("Failed to create export session.")
                self.videoSegments.forEach { url in
                    try?
                        FileManager.default.removeItem(at: url)
                }
                self.videoSegments.removeAll()
                self.didPauseDuringRecording = false
                return
            }
            exportSession.videoComposition = videoComposition
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd_HHmmss"
            let outputFileName = "merged_video_\(formatter.string(from:Date())).mov"
            let outputPath = NSTemporaryDirectory().appending(outputFileName)
            let outputURL = URL(fileURLWithPath: outputPath)
            exportSession.outputURL = outputURL
            exportSession.outputFileType = .mov
            exportSession.shouldOptimizeForNetworkUse = true
            
            if FileManager.default.fileExists(atPath: outputURL.path) {
                do {
                    try FileManager.default.removeItem(at: outputURL)
                    print("Removed existing file at output path: \(outputURL.lastPathComponent)")
                } catch {
                    print("Error removing existing file at output path: \(error.localizedDescription)")
                }
            }
            
            print("Starting video export to: \(outputURL.lastPathComponent)")
            exportSession.exportAsynchronously {
                DispatchQueue.main.async {
                    switch exportSession.status {
                    case .completed:
                        print("Video merging completed successfully! Saved to: \(outputURL.path)")
                        self.recordedVideos.append(outputURL)
                        self.appDelegate.recordedVideos1.append(outputURL)
                        print("Video recorded successfully and saved to global array: \(outputURL)")
                        UISaveVideoAtPathToSavedPhotosAlbum(outputURL.path, nil,nil, nil)
                        self.cleanupTemporaryFiles()
                        
                        GlobalData.toastView(messsage: "Video Successfully Captured..!", view: self.view)
                            if let videoCollectionVC =
                                self.storyboard?.instantiateViewController(withIdentifier:"PhotoCollectionViewController") as?
                                PhotoCollectionViewController {
                                videoCollectionVC.receivedVideoURLs = self.appDelegate.recordedVideos1
                                
                            } else {
                                print("VideoCollectionViewController not found or could not be instantiated.")
                            }
                        
                        
                    case .failed:
                        if let error = exportSession.error as NSError?
                        {
                            print("Video merging failed: \(error.localizedDescription), UserInfo: \(error.userInfo)")
                        }
                        self.cleanupTemporaryFiles()
                        self.didPauseDuringRecording = false
                    case .cancelled:
                        print("Video merging cancelled.")
                        self.cleanupTemporaryFiles()
                        self.didPauseDuringRecording = false
                    default:
                        print("Video merging status: \(exportSession.status.rawValue)")
                        break
                    }
                    self.didPauseDuringRecording = false
                }
            }
        }
    }
    func cleanupTemporaryFiles() {
        for url in videoSegments {
            do {
                try FileManager.default.removeItem(at: url)
                print("Cleaned up temporary file: \(url.lastPathComponent)")
            } catch {
                print("Error cleaning up temporary file \(url.lastPathComponent): \(error.localizedDescription)")
            }
        }
        videoSegments.removeAll()
    }
}

extension CameraViewController: UIImagePickerControllerDelegate,
                                UINavigationControllerDelegate {
    @objc func openGallary(tapgestureRecognizer: UITapGestureRecognizer) {
            if let photoCollectionVC = storyboard?.instantiateViewController(withIdentifier:"PhotoCollectionViewController") as? PhotoCollectionViewController {

                photoCollectionVC.receivedImages = appDelegate.imgArr1
                photoCollectionVC.receivedVideoURLs = self.recordedVideos

                if !appDelegate.imgArr1.isEmpty {
                    photoCollectionVC.currentMediaType = .photos
                } else if !self.recordedVideos.isEmpty {
                    photoCollectionVC.currentMediaType = .videos
                } else {
                    
                    print("No photos or videos recorded yet to open gallery.")
                    let alert = UIAlertController(title: "No Media", message: "You haven't recorded any videos or captured any photos yet.", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                    return
                }

                self.navigationController?.pushViewController(photoCollectionVC, animated: true)

            } else {
                print("Error: Could not instantiate PhotoCollectionViewController.")
            }
        }
    
    func setupGesture() {
        let gesture = UITapGestureRecognizer(target: self, action:#selector(openGallary(tapgestureRecognizer:)))
        self.btnimageView.addGestureRecognizer(gesture)
        self.btnimageView.isUserInteractionEnabled = true
    }

    func setupReloadButtonGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleReloadButtonTap))
        btnReload.addGestureRecognizer(tapGesture)
        btnReload.isUserInteractionEnabled = true
    }
    
    func handleDoneRecording() {
            delegate?.cameraViewController(self, didFinishRecordingVideos: recordedVideos)
            self.navigationController?.popViewController(animated: true)
        }


    func videoDidFinishRecording(outputFileURL: URL) {
         self.recordedVideos.append(outputFileURL)
    }
}

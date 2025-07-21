import UIKit
import AVFoundation
import MobileCoreServices

class CameraViewController: UIViewController, GallaryViewControllerDelegate, AVCaptureFileOutputRecordingDelegate {
    
    
    var imgArr: [UIImage] = []
    var recordedVideos: [URL] = []
    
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
    
    var movieOutput = AVCaptureMovieFileOutput()
    let captureSession = AVCaptureSession()
    var videoandImageReview = UIImagePickerController()
    var isRecording = false
    var btnTap: Bool = true
    var flashon: Bool = true
    var recordingDuration: Int = 0
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?
    var isPlaying: Bool = false
    var isPaused = false
    var backCamera: AVCaptureDevice?
    var frontCamera: AVCaptureDevice?
    var currentCamera: AVCaptureDevice?
    var photoOutput: AVCapturePhotoOutput?
    var cameraPreviewLayer: AVCaptureVideoPreviewLayer?
    var videoURL: URL?
    var recordingTimer: Timer?
    var recorderdURL: URL? // Keep this if used for single video path
    var videoDevice: AVCaptureDevice?
    var videoSegments: [URL] = []
    var didPauseDuringRecording: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)
        setupDevice()
        setUpCapyureSession()
        setupPreviewLayer()
        startRunningCaptureSession()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func setupDevice() {
        let deviceDiscoverySession = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInWideAngleCamera], mediaType: AVMediaType.video, position: .unspecified)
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
    
    func setUpCapyureSession() {
        captureSession.sessionPreset = AVCaptureSession.Preset.high
    }
    
    func setupPreviewLayer() {
        // Ensure the session is stopped before reconfiguring
        captureSession.stopRunning()

        // Remove existing inputs and outputs
        for input in captureSession.inputs {
            captureSession.removeInput(input)
        }
        for output in captureSession.outputs {
            captureSession.removeOutput(output)
        }
        
        do {
            // Add video input
            guard let currentCamera = currentCamera else {
                print("No current camera available.")
                return
            }
            let captureDeviceInput = try AVCaptureDeviceInput(device: currentCamera)
            if captureSession.canAddInput(captureDeviceInput) {
                captureSession.addInput(captureDeviceInput)
            } else {
                print("Failed to add video input.")
                return
            }
            
            // Add audio input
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
            
            // Add photo output
            photoOutput = AVCapturePhotoOutput()
            if captureSession.canAddOutput(photoOutput!) {
                captureSession.addOutput(photoOutput!)
            } else {
                print("Failed to add photo output.")
            }
            
            // Add movie output
            if captureSession.canAddOutput(movieOutput) {
                captureSession.addOutput(movieOutput)
            } else {
                print("Failed to add movie output.")
            }
            
            // Set up preview layer
            if cameraPreviewLayer == nil {
                cameraPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
                view.layer.addSublayer(cameraPreviewLayer!)
                cameraPreviewLayer?.videoGravity = .resizeAspectFill
            }
            cameraPreviewLayer?.frame = view.layer.frame
            
        } catch {
            print("Error setting up preview layer or inputs: \(error.localizedDescription)")
        }
        
        // Start running the session again after reconfiguration
        captureSession.startRunning()
    }
    
    func startRunningCaptureSession() {
        // Bring UI elements to front after setting up camera layer
        view.bringSubviewToFront(btnBack)
        view.bringSubviewToFront(optionView)
        view.bringSubviewToFront(cameraView) // This seems redundant if cameraView is the preview container
        view.bringSubviewToFront(lblTimer)
        // captureSession.startRunning() // Already called in setupPreviewLayer
    }
    
    @IBAction func btnCameraTapped(_ sender: UIButton) {
        print("BtnCamera tapped (Photo Mode)")
        
        if isRecording {
            movieOutput.stopRecording()
            isRecording = false
            isPaused = false
            stopTimer()
        } else if !videoSegments.isEmpty {
            mergeVideoSegments()
        }
        
        if let device = currentCamera, device.hasTorch {
            do {
                try device.lockForConfiguration()
                device.torchMode = .off
                device.unlockForConfiguration()
                flashimgView.image = UIImage(named: "flash-off")
                flashon = false
            } catch {
                print("Error turning off torch when switching to photo mode: \(error)")
            }
        }
        
        photoTappedImage.setImage(UIImage(systemName: "circle"), for: .normal)
        btnPhoto.tintColor = .yellow
        btnVideo.tintColor = .white
        btnTap = true
        lblTimer.isHidden = true
        btnReload.image = (UIImage(named: "cameraRotate"))
        didPauseDuringRecording = false
    }
    
    @IBAction func btnVideoTapped(_ sender: UIButton) {
        print("btnVideo tapp")
        photoTappedImage.setImage(UIImage(named: "button"), for: .normal)
        btnVideo.tintColor = .yellow
        btnPhoto.tintColor = .white
        btnTap = false
        
        if let device = currentCamera, device.hasTorch {
            do {
                try device.lockForConfiguration()
                device.torchMode = .off
                device.unlockForConfiguration()
                flashimgView.image = UIImage(named: "flash-off")
                flashon = false
            } catch {
                print("Error turning off torch when entering video mode: \(error)")
            }
        }
    }
    
    @IBAction func btnTapped(_ sender: UIButton) {
        if btnTap { // Photo capture
            if let photoOutput = photoOutput {
                let photoSettings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
                photoSettings.isHighResolutionPhotoEnabled = true
                photoSettings.flashMode = flashon ? .on : .off
                
                // Set photo orientation based on device orientation
                if let photoOutputConnection = photoOutput.connection(with: .video) {
                    if photoOutputConnection.isVideoOrientationSupported {
                        if let orientation = self.photoOutputOrientation() {
                            photoOutputConnection.videoOrientation = orientation
                        }
                    }
                }
                
                photoOutput.capturePhoto(with: photoSettings, delegate: self)
            } else {
                print("photoOutput is nil, cannot capture photo.")
            }
        } else { // Video recording
            guard let device = currentCamera, device.hasTorch else {
                print("Torch not available on this device")
                handleVideoRecording()
                return
            }
            
            do {
                try device.lockForConfiguration()
                
                if !isRecording {
                    if device.hasTorch && device.isTorchAvailable {
                        if flashon {
                            try device.setTorchModeOn(level: AVCaptureDevice.maxAvailableTorchLevel)
                        } else {
                            device.torchMode = .off
                        }
                    }
                    
                    lblTimer.isHidden = false
                    photoTappedImage.setImage(UIImage(named: "redCircle"), for: .normal)
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyyMMdd_HHmmss"
                    let fileName = "output_\(formatter.string(from: Date())).mov"
                    let outputPath = NSTemporaryDirectory().appending(fileName)
                    let outputFileURL = URL(fileURLWithPath: outputPath)
                    
                    if FileManager.default.fileExists(atPath: outputFileURL.path) {
                        try? FileManager.default.removeItem(at: outputFileURL)
                    }
                    
                    // Set video orientation for recording
                    if let movieOutputConnection = movieOutput.connection(with: .video) {
                        if movieOutputConnection.isVideoOrientationSupported {
                            if let orientation = self.videoOutputOrientation() {
                                movieOutputConnection.videoOrientation = orientation
                            }
                        }
                    }

                    movieOutput.startRecording(to: outputFileURL, recordingDelegate: self)
                    isRecording = true
                    isPaused = false
                    startTimer()
                    btnReload.image = UIImage(named: "pause")
                    didPauseDuringRecording = false
                    
                } else {
                    print("recording stop ho gaya")
                    movieOutput.stopRecording()
                    photoTappedImage.setImage(UIImage(named: "button"), for: .normal)
                    isRecording = false
                    isPaused = false
                    stopTimer()
                    device.torchMode = .off
                    btnReload.image = UIImage(named: "cameraRotate")
                }
                device.unlockForConfiguration()
            } catch {
                print("Torch configuration failed: \(error)")
            }
        }
    }
    
    func handleVideoRecording() {
        if !isRecording {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd_HHmmss"
            let fileName = "output_\(formatter.string(from: Date())).mov"
            let outputPath = NSTemporaryDirectory().appending(fileName)
            let outputFileURL = URL(fileURLWithPath: outputPath)
            
            if FileManager.default.fileExists(atPath: outputFileURL.path) {
                try? FileManager.default.removeItem(at: outputFileURL)
            }
            
            // Set video orientation for recording
            if let movieOutputConnection = movieOutput.connection(with: .video) {
                if movieOutputConnection.isVideoOrientationSupported {
                    if let orientation = self.videoOutputOrientation() {
                        movieOutputConnection.videoOrientation = orientation
                    }
                }
            }

            movieOutput.startRecording(to: outputFileURL, recordingDelegate: self)
            isRecording = true
            isPaused = false
            startTimer()
            btnReload.image = UIImage(named: "pause")
            didPauseDuringRecording = false
            
        } else {
            movieOutput.stopRecording()
            isRecording = false
            isPaused = false
            stopTimer()
            btnReload.image = UIImage(named: "cameraRotate")
        }
    }
    
    
    @IBAction func btnFlash(_ sender: UIButton) {
        if flashon {
            print("flash button off")
            flashimgView.image = UIImage(named: "flash-off")
            flashon = false
            
            if !btnTap && isRecording {
                if let device = currentCamera, device.hasTorch {
                    do {
                        try device.lockForConfiguration()
                        device.torchMode = .off
                        device.unlockForConfiguration()
                        flashimgView.image = UIImage(named: "flash-off")
                        flashon = false
                    } catch {
                        print("Error turning off torch during recording: \(error)")
                    }
                }
            }
        } else {
            print("flash button on")
            flashimgView.image = UIImage(named: "flash")
            flashon = true
            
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
    
    @IBAction func btnRotate(_ sender: UIButton) {
        print("Rotate button tapped")
        
        // Ensure capture session is not running during configuration changes for stability
        captureSession.stopRunning()
        
        if btnTap { // Photo mode camera rotation
            currentCamera = (currentCamera?.position == .back) ? frontCamera : backCamera
            setupPreviewLayer() // Reconfigure the session for the new camera
            btnReload.image = UIImage(named: "cameraRotate")
        } else { // Video mode camera rotation or pause/resume
            if isRecording {
                if isPaused {
                    isPaused = false
                    btnReload.image = UIImage(named: "pause")
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyyMMdd_HHmmss"
                    let fileName = "output_\(formatter.string(from: Date()))_segment.mov"
                    let outputPath = NSTemporaryDirectory().appending(fileName)
                    let outputFileURL = URL(fileURLWithPath: outputPath)
                    
                    if FileManager.default.fileExists(atPath: outputFileURL.path) {
                        try? FileManager.default.removeItem(at: outputFileURL)
                    }
                    
                    // Set video orientation for recording
                    if let movieOutputConnection = movieOutput.connection(with: .video) {
                        if movieOutputConnection.isVideoOrientationSupported {
                            if let orientation = self.videoOutputOrientation() {
                                movieOutputConnection.videoOrientation = orientation
                            }
                        }
                    }

                    movieOutput.startRecording(to: outputFileURL, recordingDelegate: self)
                    startTimer()
                    print("Recording resumed.")
                } else {
                    isPaused = true
                    didPauseDuringRecording = true
                    pauseTimer()
                    movieOutput.stopRecording()
                    btnReload.image = UIImage(named: "play")
                    print("Recording paused.")
                }
            } else {
                if !videoSegments.isEmpty {
                    print("Cannot rotate camera while segments are pending merge. Merging now.")
                    mergeVideoSegments()
                }
                
                // Reconfigure session for camera switch in video mode (when not recording)
                currentCamera = (currentCamera?.position == .back) ? frontCamera : backCamera
                setupPreviewLayer() // Reconfigure the session for the new camera
                btnReload.image = UIImage(named: "cameraRotate")
                print("Camera rotated in video mode (not recording).")
            }
        }
        // Always restart the session after making changes
        captureSession.startRunning()
    }
    
    func startTimer() {
        lblTimer.isHidden = false
        if recordingTimer == nil {
            recordingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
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
    
    func stopVideoPlayback() {
        player?.pause()
        playerLayer?.removeFromSuperlayer()
        player = nil
        playerLayer = nil
        isPlaying = false
        btnReload.image = (UIImage(named: "cameraRotate"))
        lblTimer.isHidden = true
    }
    
    func didSaveImage(_ image: UIImage) {
        btnimageView.image = image
        imgArr.append(image)
    }

    // Helper to determine photo output orientation
    func photoOutputOrientation() -> AVCaptureVideoOrientation? {
        switch UIDevice.current.orientation {
        case .portrait: return .portrait
        case .portraitUpsideDown: return .portraitUpsideDown
        case .landscapeLeft: return .landscapeRight // iOS quirk
        case .landscapeRight: return .landscapeLeft // iOS quirk
        default: return nil
        }
    }
    
    // Helper to determine video output orientation
    func videoOutputOrientation() -> AVCaptureVideoOrientation? {
        switch UIDevice.current.orientation {
        case .portrait: return .portrait
        case .portraitUpsideDown: return .portraitUpsideDown
        case .landscapeLeft: return .landscapeRight // iOS quirk for video
        case .landscapeRight: return .landscapeLeft // iOS quirk for video
        default: return nil
        }
    }
}

extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: (any Error)?) {
        guard error == nil else {
            print("Error capturing photo: \(error)")
            return
        }
        
        guard let imageData = photo.fileDataRepresentation() else {
            print("Failed to get image data from AVCapturePhoto.")
            return
        }
        
        var capturedImage = UIImage(data: imageData)
        
        // Adjust orientation and mirroring for front camera
        if let image = capturedImage, currentCamera?.position == .front {
            // Apply mirroring and correct orientation if needed
            if let ciImage = CIImage(data: imageData) {
                let context = CIContext(options: nil)
                if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
                    // Determine the correct orientation based on device orientation
                    let orientation: UIImage.Orientation
                    switch UIDevice.current.orientation {
                    case .portrait:
                        orientation = .leftMirrored // This makes front camera photos appear correct in portrait
                    case .landscapeLeft:
                        orientation = .upMirrored
                    case .landscapeRight:
                        orientation = .downMirrored
                    case .portraitUpsideDown:
                        orientation = .rightMirrored
                    default:
                        orientation = .upMirrored // Fallback or handle appropriately
                    }
                    capturedImage = UIImage(cgImage: cgImage, scale: image.scale, orientation: orientation)
                }
            }
        } else if let image = capturedImage, currentCamera?.position == .back {
            // For back camera, ensure correct orientation is applied based on device
            if let ciImage = CIImage(data: imageData) {
                let context = CIContext(options: nil)
                if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
                    let orientation: UIImage.Orientation
                    switch UIDevice.current.orientation {
                    case .portrait:
                        orientation = .up
                    case .landscapeLeft:
                        orientation = .left
                    case .landscapeRight:
                        orientation = .right
                    case .portraitUpsideDown:
                        orientation = .down
                    default:
                        orientation = .up
                    }
                    capturedImage = UIImage(cgImage: cgImage, scale: image.scale, orientation: orientation)
                }
            }
        }
        
        guard let finalImage = capturedImage else {
            print("Failed to create final UIImage after processing.")
            return
        }
        
        UIImageWriteToSavedPhotosAlbum(finalImage, nil, nil, nil)
        print("Photo captured successfully and saved to album!")
        
        btnimageView.image = finalImage
        imgArr.append(finalImage)
        
        if flashon {
            if let device = currentCamera, device.hasTorch {
                do {
                    try device.lockForConfiguration()
                    device.torchMode = .off
                    device.unlockForConfiguration()
                    flashimgView.image = UIImage(named: "flash-off")
                    flashon = false // Reset flash state visually
                } catch {
                    print("Error turning off torch after photo capture: \(error)")
                }
            }
        }
    }
    
    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: (any Error)?) {
        if let error = error {
            print("Error recording video: \(error.localizedDescription)")
            
            if let nsError = error as NSError?, nsError.domain == AVFoundationErrorDomain && nsError.code == -11807 {
                if let underlyingError = nsError.userInfo[NSUnderlyingErrorKey] as? NSError, underlyingError.domain == NSOSStatusErrorDomain, underlyingError.code == -16411 {
                    DispatchQueue.main.async {
                        let alert = UIAlertController(title: "Storage Full", message: "There isn't enough free space on your device to continue recording. Please free up some space and try again.", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                } else {
                    DispatchQueue.main.async {
                        let alert = UIAlertController(title: "Recording Error", message: "Video recording stopped unexpectedly: \(error.localizedDescription)", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    let alert = UIAlertController(title: "Recording Error", message: "An unexpected error occurred during recording: \(error.localizedDescription)", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
            }
            
            if let index = videoSegments.firstIndex(of: outputFileURL) {
                videoSegments.remove(at: index)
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
        } else if isRecording {
            print("Continuous recording segment finished. Not merging yet.")
        }
    }
}

extension UIImage{
    static func convert(from ciImage: CIImage) -> UIImage{
        let context:CIContext = CIContext.init(options: nil)
        let cgImage:CGImage = context.createCGImage(ciImage, from: ciImage.extent)!
        let image:UIImage = UIImage.init(cgImage: cgImage)
        return image
    }
}

extension CameraViewController {
    func mergeVideoSegments() {
        guard !videoSegments.isEmpty else {
            print("No video segments to merge.")
            return
        }
        
        print("Attempting to merge \(videoSegments.count) video segments...")
        
        let composition = AVMutableComposition()
        let videoComposition = AVMutableVideoComposition()
        var videoInstructions: [AVMutableVideoCompositionInstruction] = []
        
        var assetsToMerge: [AVURLAsset] = []
        for url in videoSegments {
            let asset = AVURLAsset(url: url)
            assetsToMerge.append(asset)
        }
        
        // Use a DispatchGroup to wait for all assets to be loaded
        let loadingGroup = DispatchGroup()
        for asset in assetsToMerge {
            loadingGroup.enter()
            asset.loadValuesAsynchronously(forKeys: ["tracks", "duration"]) {
                var error: NSError?
                if asset.statusOfValue(forKey: "tracks", error: &error) == .failed ||
                    asset.statusOfValue(forKey: "duration", error: &error) == .failed {
                    print("Failed to load tracks/duration for asset at \(asset.url.lastPathComponent): \(error?.localizedDescription ?? "Unknown error")")
                }
                loadingGroup.leave()
            }
        }
        
        loadingGroup.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            
            let validAssetsToMerge = assetsToMerge.filter { asset in
                return asset.statusOfValue(forKey: "tracks", error: nil) == .loaded &&
                asset.statusOfValue(forKey: "duration", error: nil) == .loaded
            }
            
            guard !validAssetsToMerge.isEmpty else {
                print("No valid assets to merge after loading. Cannot merge.")
                self.cleanupTemporaryFiles() // Clean up invalid segments
                return
            }
            
            guard let compositionVideoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
                  let compositionAudioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
                print("Failed to create mutable composition tracks.")
                self.cleanupTemporaryFiles()
                return
            }
            
            var currentTime = CMTime.zero
            var maxNaturalSize = CGSize.zero
            
            for asset in validAssetsToMerge {
                if let assetVideoTrack = asset.tracks(withMediaType: .video).first {
                    do {
                        let timeRange = CMTimeRange(start: .zero, duration: assetVideoTrack.timeRange.duration)
                        try compositionVideoTrack.insertTimeRange(timeRange, of: assetVideoTrack, at: currentTime)
                        
                        let instruction = AVMutableVideoCompositionInstruction()
                        instruction.timeRange = CMTimeRange(start: currentTime, duration: assetVideoTrack.timeRange.duration)
                        let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: compositionVideoTrack)
                        
                        let transform = assetVideoTrack.preferredTransform
                        let videoSize = assetVideoTrack.naturalSize
                        let transformedSize = videoSize.applying(transform)
                        let finalVideoSize = CGSize(width: abs(transformedSize.width), height: abs(transformedSize.height))
                        
                        if maxNaturalSize == .zero {
                            maxNaturalSize = finalVideoSize
                        } else {
                            maxNaturalSize.width = max(maxNaturalSize.width, finalVideoSize.width)
                            maxNaturalSize.height = max(maxNaturalSize.height, finalVideoSize.height)
                        }
                        
                        // Apply the transform for correct orientation
                        layerInstruction.setTransform(transform, at: currentTime)
                        instruction.layerInstructions = [layerInstruction]
                        videoInstructions.append(instruction)
                        
                    } catch {
                        print("Error inserting video track from \(asset.url.lastPathComponent): \(error.localizedDescription)")
                    }
                } else {
                    print("No video track found for asset at \(asset.url.lastPathComponent). This segment might be ignored for video.")
                }
                
                if let assetAudioTrack = asset.tracks(withMediaType: .audio).first {
                    do {
                        try compositionAudioTrack.insertTimeRange(CMTimeRange(start: .zero, duration: assetAudioTrack.timeRange.duration), of: assetAudioTrack, at: currentTime)
                    } catch {
                        print("Error inserting audio track from \(asset.url.lastPathComponent): \(error.localizedDescription)")
                    }
                } else {
                    print("No audio track found for asset at \(asset.url.lastPathComponent). This segment might be ignored for audio.")
                }
                currentTime = CMTimeAdd(currentTime, asset.duration)
            }
            
            if !videoInstructions.isEmpty {
                videoComposition.instructions = videoInstructions
                videoComposition.renderSize = maxNaturalSize // Set render size based on the largest segment
                videoComposition.frameDuration = CMTime(value: 1, timescale: 30) // Assuming 30 FPS
                print("Video composition created with render size: \(videoComposition.renderSize) and \(videoInstructions.count) instructions.")
            } else {
                print("No video instructions generated. Cannot merge video.")
                self.cleanupTemporaryFiles()
                return
            }
            
            guard let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
                print("Failed to create export session.")
                self.cleanupTemporaryFiles()
                return
            }
            
            exportSession.videoComposition = videoComposition
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyyMMdd_HHmmss"
            let outputFileName = "merged_video_\(formatter.string(from: Date())).mov"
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
                        UISaveVideoAtPathToSavedPhotosAlbum(outputURL.path, nil, nil, nil)
                        self.cleanupTemporaryFiles()
                        
                        let activityIndicator = UIActivityIndicatorView(style: .large)
                        activityIndicator.center = self.view.center
                        activityIndicator.color = .white
                        activityIndicator.hidesWhenStopped = true
                        self.view.addSubview(activityIndicator)
                        self.view.bringSubviewToFront(activityIndicator)
                        
                        DispatchQueue.main.async {
                            activityIndicator.startAnimating()
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                if let videoCollectionVC = self.storyboard?.instantiateViewController(withIdentifier: "VideoCollectionViewController") as? VideoCollectionViewController {
                                    videoCollectionVC.videoURLs = self.recordedVideos
                                    
                                    videoCollectionVC.onThumbnailsLoaded = {
                                        DispatchQueue.main.async {
                                            activityIndicator.stopAnimating()
                                        }
                                    }
                                    
                                    self.navigationController?.pushViewController(videoCollectionVC, animated: true)
                                } else {
                                    activityIndicator.stopAnimating()
                                }
                            }
                        }
                    case .failed:
                        print("Video merging failed: \(exportSession.error?.localizedDescription ?? "Unknown error")")
                        if let exportError = exportSession.error as NSError? {
                            print("Export error code: \(exportError.code)")
                            print("Export error domain: \(exportError.domain)")
                            if let underlyingError = exportError.userInfo[NSUnderlyingErrorKey] as? NSError {
                                print("Underlying error: \(underlyingError.localizedDescription)")
                            }
                        }
                        self.cleanupTemporaryFiles()
                    case .cancelled:
                        print("Video merging cancelled.")
                        self.cleanupTemporaryFiles()
                    default:
                        break
                    }
                }
            }
        }
    }
    
    // Helper function to clean up temporary video segments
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

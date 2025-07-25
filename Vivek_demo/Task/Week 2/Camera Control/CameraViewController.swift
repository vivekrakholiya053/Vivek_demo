import UIKit
import AVFoundation
import MobileCoreServices

class CameraViewController: UIViewController, GallaryViewControllerDelegate,
                            AVCaptureFileOutputRecordingDelegate {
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
        setupGesture() // For btnimageView (gallery)
        setupReloadButtonGesture() // New: For btnReload (rotate/pause/play)
        setupDevice()
        setUpCaptureSession()
        configureSessionInputsAndOutputs()
        setupPreviewLayerDisplay()
        startRunningCaptureSession()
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
            cameraPreviewLayer?.videoGravity = .resizeAspectFill
            cameraPreviewLayer?.frame = cameralayerView.layer.bounds
            cameralayerView.layer.addSublayer(cameraPreviewLayer!)
        }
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
        }
        
        if let device = currentCamera, device.hasTorch && device.isTorchAvailable {
            do {
                try device.lockForConfiguration()
                if device.torchMode == .on {
                    device.torchMode = .off
                }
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
        print("btnVideo tapped")
        if btnTap {
            photoTappedImage.setImage(UIImage(named: "button"), for: .normal)
            btnVideo.tintColor = .yellow
            btnPhoto.tintColor = .white
            btnTap = false
            
            if let device = currentCamera, device.hasTorch && device.isTorchAvailable {
                do {
                    try device.lockForConfiguration()
                    if device.torchMode == .on {
                        device.torchMode = .off
                    }
                    device.unlockForConfiguration()
                    flashimgView.image = UIImage(named: "flash-off")
                    flashon = false
                } catch {
                    print("Error turning off torch when entering video mode: \(error)")
                }
            }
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
            if let photoOutput = photoOutput {
                let photoSettings = AVCapturePhotoSettings(format:
                                                            [AVVideoCodecKey: AVVideoCodecType.jpeg])
                photoSettings.isHighResolutionPhotoEnabled = true
                if flashon {
                    photoSettings.flashMode = .on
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
                // START Recording
                if device.hasTorch && device.isTorchAvailable {
                    if flashon {
                        try device.setTorchModeOn(level: AVCaptureDevice.maxAvailableTorchLevel)
                    } else {
                        if device.torchMode == .on {
                            device.torchMode = .off
                        }
                    }
                }
                
                photoTappedImage.setImage(UIImage(named: "redCircle"), for: .normal)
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
                btnReload.image = UIImage(named: "pause") // Change to pause icon
                didPauseDuringRecording = false
                
            } else {
                // STOP Recording
                print("Recording stop initiated from main button.")
                movieOutput?.stopRecording()
                photoTappedImage.setImage(UIImage(named: "button"), for: .normal)
                isRecording = false
                isPaused = false
                stopTimer()
                
                if device.hasTorch && device.isTorchAvailable && device.torchMode == .on {
                    device.torchMode = .off
                }
                
                btnReload.image = UIImage(named: "cameraRotate") // Reset to rotate icon
            }
            device.unlockForConfiguration()
        } catch {
            print("Torch configuration failed: \(error)")
        }
    }
    
    @IBAction func btnFlash(_ sender: UIButton) {
        if flashon {
            print("flash button off")
            flashimgView.image = UIImage(named: "flash-off")
            flashon = false
            if !btnTap && isRecording {
                if let device = currentCamera, device.hasTorch &&
                    device.isTorchAvailable {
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
        } else {
            print("flash button on")
            flashimgView.image = UIImage(named: "flash")
            flashon = true
            if !btnTap && isRecording {
                if let device = currentCamera, device.hasTorch &&
                    device.isTorchAvailable {
                    do {
                        try device.lockForConfiguration()
                        try device.setTorchModeOn(level:
                                                    AVCaptureDevice.maxAvailableTorchLevel)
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
            // Camera rotation logic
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
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard error == nil else {
            print("Error capturing photo: \(String(describing:error?.localizedDescription))")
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
                if let cgImage = context.createCGImage(ciImage, from:
                                                        ciImage.extent) {
                    capturedImage = UIImage(cgImage: cgImage, scale: image.scale,
                                            orientation: .leftMirrored)
                }
            }
        }
        guard var finalImage = capturedImage else {
            print("Failed to create final UIImage after processing.")
            return
        }
        
//        if finalImage.imageOrientation != .up {
//            UIGraphicsBeginImageContextWithOptions(finalImage.size, false,
//                                                   finalImage.scale)
//            finalImage.draw(in: CGRect(origin: .zero, size: finalImage.size))
//            
//            if
//                let reorientedImage =
//                    UIGraphicsGetImageFromCurrentImageContext() {
//                finalImage = reorientedImage
//            }
//            UIGraphicsEndImageContext()
//        }
        
        let fixedImage = UIImage(cgImage: finalImage.cgImage!,scale: 1.0,orientation: .right)
        UIImageWriteToSavedPhotosAlbum(fixedImage, nil, nil, nil)
        print("Photo captured successfully and saved to album!")
        btnimageView.image = finalImage
        imgArr.append(finalImage)
        
    }
    
    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo
                    outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        
        if
            let error = error {
            print("Error recording video: \(error.localizedDescription)")
            
            if
                let nsError = error as NSError?, nsError.domain ==
                    AVFoundationErrorDomain && nsError.code == -11807 {
                
                if
                    let underlyingError = nsError.userInfo[NSUnderlyingErrorKey] as?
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
                let durationStatus = asset.statusOfValue(forKey: "duration", error:
                                                            &error)
                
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
                        UISaveVideoAtPathToSavedPhotosAlbum(outputURL.path, nil,nil, nil)
                        self.cleanupTemporaryFiles()
                        
                        let activityIndicator = UIActivityIndicatorView(style: .large)
                        activityIndicator.center = self.view.center
                        activityIndicator.color = .white
                        activityIndicator.hidesWhenStopped = true
                        self.view.addSubview(activityIndicator)
                        self.view.bringSubviewToFront(activityIndicator)
                        
                        activityIndicator.startAnimating()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            activityIndicator.stopAnimating()
                            if let videoCollectionVC =
                                self.storyboard?.instantiateViewController(withIdentifier:"VideoCollectionViewController") as?
                                VideoCollectionViewController {
                                videoCollectionVC.videoURLs = self.recordedVideos
                                self.navigationController?.pushViewController(videoCollectionVC, animated:true)
                            } else {
                                print("VideoCollectionViewController not found or could not be instantiated.")
                            }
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
        if !imgArr.isEmpty {
            if let nextVC = storyboard?.instantiateViewController(withIdentifier:"PhotoCollectionViewController") as?
                PhotoCollectionViewController {
                nextVC.receivedImages = imgArr
                self.navigationController?.pushViewController(nextVC, animated:true)
                return
            }
        }
        if !recordedVideos.isEmpty {
            if let videoCollectionVC =
                storyboard?.instantiateViewController(withIdentifier:"VideoCollectionViewController") as?
                VideoCollectionViewController {
                videoCollectionVC.videoURLs = recordedVideos
                self.navigationController?.pushViewController(videoCollectionVC,animated: true)
                return
            }
        }
        
        
        
        if recordedVideos.isEmpty && imgArr.isEmpty {
            print("No photos or videos recorded yet to open gallery.")
            let alert = UIAlertController(title: "No Media", message: "You haven't recorded any videos or captured any photos yet.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            self.present(alert, animated: true, completion: nil)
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
}

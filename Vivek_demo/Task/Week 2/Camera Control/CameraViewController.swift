import UIKit
import AVFoundation
import MobileCoreServices

class CameraViewController: UIViewController, GallaryViewControllerDelegate, AVCaptureFileOutputRecordingDelegate, VideoViewControllerDelegate {

    func didSaveVideo(url: URL) {
        self.recorderdURL = url
    }

    var imgArr: [UIImage] = []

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
    var btnTap: Bool = true // true for photo, false for video
    var flashOn : Bool = true
    var recordingDuration: Int = 0
    var player: AVPlayer?
    var playerLayer: AVPlayerLayer?
    var isPlaying: Bool = false
    var isPaused = false // Tracks if recording is currently paused

    var backCamera : AVCaptureDevice?
    var frontCamera : AVCaptureDevice?
    var currentCamera : AVCaptureDevice?
    var photoOutput : AVCapturePhotoOutput?
    var cameraPreviewLayer : AVCaptureVideoPreviewLayer?
    var videoURL : URL?
    var recordingTimer: Timer?
    var recorderdURL : URL?
    var videoDevice: AVCaptureDevice?
   
    var videoSegments: [URL] = []
    var didPauseDuringRecording: Bool = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupGesture()
        setUpCapyureSession()
        setupDevice()
        setupPreviewLayer()
        startRunningCaptureSession()
    }

    func setupDevice() {
        let deviceDiscoverySession = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInWideAngleCamera], mediaType: AVMediaType.video, position: .unspecified)
        let devices = deviceDiscoverySession.devices

        for device in devices {
            if device.position == AVCaptureDevice.Position.back {
                backCamera = device
            }
            else if device.position == AVCaptureDevice.Position.front {
                frontCamera = device
            }
        }
        currentCamera = backCamera
    }

    func setUpCapyureSession() {
        captureSession.sessionPreset = AVCaptureSession.Preset.high
    }

    func setupPreviewLayer() {
        do {
            let captureDeviceInput = try AVCaptureDeviceInput(device: currentCamera!)
            // Remove existing inputs/outputs to reconfigure
            for input in captureSession.inputs {
                captureSession.removeInput(input)
            }
            for output in captureSession.outputs {
                captureSession.removeOutput(output)
            }

            // Add Video Input
            if captureSession.canAddInput(captureDeviceInput) {
                captureSession.addInput(captureDeviceInput)
            } else {
                print("Failed to add video input.")
                return
            }

            // --- NEW: Add Audio Input ---
            if let audioDevice = AVCaptureDevice.default(for: .audio) {
                do {
                    let audioInput = try AVCaptureDeviceInput(device: audioDevice)
                    if captureSession.canAddInput(audioInput) {
                        captureSession.addInput(audioInput)
                        print("Audio input added to capture session.")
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

            // Add Movie File Output
            if captureSession.canAddOutput(movieOutput) {
                captureSession.addOutput(movieOutput)
            } else {
                print("Failed to add movie output.")
            }

            cameraPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
            view.layer.addSublayer(cameraPreviewLayer!)
            cameraPreviewLayer?.videoGravity = .resizeAspectFill
            cameraPreviewLayer?.frame = view.layer.frame

        } catch {
            print("Error setting up preview layer or inputs: \(error.localizedDescription)")
        }
    }
    func startRunningCaptureSession() {
        view.bringSubviewToFront(optionView)
        view.bringSubviewToFront(cameraView)
        view.bringSubviewToFront(optionView)
        view.bringSubviewToFront(cameraView)
        view.bringSubviewToFront(lblTimer)
        captureSession.startRunning()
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
       
        // Always turn off torch when switching to photo mode
        if let device = currentCamera, device.hasTorch {
            do {
                try device.lockForConfiguration()
                device.torchMode = .off
                device.unlockForConfiguration()
                flashimgView.image = UIImage(named: "flash-off") // Update UI to reflect torch off
                flashOn = false // Update flashOn state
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
                flashOn = false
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
                photoSettings.flashMode = flashOn ? .on : .off

                photoOutput.isHighResolutionCaptureEnabled = true
                photoOutput.capturePhoto(with: photoSettings, delegate: self)
            } else {
                print("photoOutput is nil, cannot capture photo.")
            }
        } else { // Video recording
            guard let device = currentCamera, device.hasTorch else {
                print("Torch not available on this device")
                return
            }
            do {
                try device.lockForConfiguration()

                if !isRecording { // Start recording
                    if device.hasTorch && device.isTorchAvailable {
                        if flashOn {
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

                    movieOutput.startRecording(to: outputFileURL, recordingDelegate: self)
                    isRecording = true
                    isPaused = false
                    startTimer()
                    btnReload.image = UIImage(named: "pause")

                    didPauseDuringRecording = false

                } else { // Stop recording
                    print("recording stop ho gaya")
                    movieOutput.stopRecording()
                    photoTappedImage.setImage(UIImage(named: "button"), for: .normal)
                    isRecording = false
                    isPaused = false
                    stopTimer()
                    device.torchMode = .off // Turn off torch when recording stops
                    btnReload.image = UIImage(named: "cameraRotate")
                }

                device.unlockForConfiguration()

            } catch {
                print("Torch configuration failed: \(error)")
            }
        }
    }

    @IBAction func btnFlash(_ sender: UIButton) {
        if flashOn {
            print("flash button off")
            flashimgView.image = UIImage(named: "flash-off")
            flashOn = false
            // If in video mode and recording, turn off the torch
            if !btnTap && isRecording {
                if let device = currentCamera, device.hasTorch {
                    do {
                        try device.lockForConfiguration()
                        device.torchMode = .off
                        device.unlockForConfiguration()
                    } catch {
                        print("Error turning off torch during recording: \(error)")
                    }
                }
            }
        }
        else{
            print("flash button on")
            flashimgView.image = UIImage(named: "flash")
            flashOn = true
            // If in video mode and recording, turn on the torch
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
        if btnTap { // Photo mode
            captureSession.beginConfiguration()
            for input in captureSession.inputs {
                if let deviceInput = input as? AVCaptureDeviceInput {
                    captureSession.removeInput(deviceInput)
                    break
                }
            }
            currentCamera = (currentCamera?.position == .back) ? frontCamera : backCamera
            if let newInput = try? AVCaptureDeviceInput(device: currentCamera!),
               captureSession.canAddInput(newInput) {
                captureSession.addInput(newInput)
            }
            captureSession.commitConfiguration()
            btnReload.image = UIImage(named: "cameraRotate")
        } else { // Video mode
            if isRecording {
                if isPaused {
                    // Resume recording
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
                    movieOutput.startRecording(to: outputFileURL, recordingDelegate: self)
                    startTimer() // Resume timer
                    print("Recording resumed.")
                } else {
                    isPaused = true
                    didPauseDuringRecording = true
                    pauseTimer() // Pause timer
                    movieOutput.stopRecording() // This will trigger fileOutput
                    btnReload.image = UIImage(named: "play")
                    print("Recording paused.")
                }
            } else {
                if !videoSegments.isEmpty {
                    print("Cannot rotate camera while segments are pending merge. Merging now.")
                    mergeVideoSegments()
                } else {
                    // Only rotate if not in a state where segments need merging
                    captureSession.beginConfiguration()
                    for input in captureSession.inputs {
                        if let currentInput = input as? AVCaptureDeviceInput {
                            captureSession.removeInput(currentInput)
                            break
                        }
                    }
                    currentCamera = (currentCamera?.position == .back) ? frontCamera : backCamera
                    if let newInput = try? AVCaptureDeviceInput(device: currentCamera!),
                       captureSession.canAddInput(newInput) {
                        captureSession.addInput(newInput)
                    }
                    captureSession.commitConfiguration()
                    btnReload.image = UIImage(named: "cameraRotate")
                    print("Camera rotated in video mode (not recording).")
                }
            }
        }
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
        recordingDuration = 0 // Reset duration only when recording is fully stopped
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
}

extension CameraViewController: AVCapturePhotoCaptureDelegate {

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: (any Error)?) {
        guard error == nil else {
            print("Error capturing photo: \(error)")
            return
        }

        guard let imageData = photo.fileDataRepresentation(),
              let capturedImage = UIImage(data: imageData) else {
            print("Failed to convert Image data to image")
            return
        }
        UIImageWriteToSavedPhotosAlbum(capturedImage, nil, nil, nil)

        print("Photo captured successfully!")
        btnimageView.image = capturedImage
        imgArr.append(capturedImage)
       
        // If flash was on for photo capture, turn it off after capturing
        if flashOn {
            if let device = currentCamera, device.hasTorch {
                do {
                    try device.lockForConfiguration()
                    device.torchMode = .off
                    device.unlockForConfiguration()
                    flashimgView.image = UIImage(named: "flash-off") // Update UI
                    flashOn = false // Update state
                } catch {
                    print("Error turning off torch after photo capture: \(error)")
                }
            }
        }
    }

    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: (any Error)?) {
        if let error = error {
            print("Error recording video: \(error)")
            // Handle error, maybe clear segments if the last one failed
            return
        }

        print("Video segment recorded to: \(outputFileURL.lastPathComponent)")

        // Always add the finished segment to the array
        videoSegments.append(outputFileURL)
        print("Segment added to array for merging. Total segments: \(videoSegments.count)")

        // If recording was fully stopped (not just paused) AND a pause occurred, then merge.
        // If recording was fully stopped AND NO pause occurred, save directly.
        if !isRecording && !isPaused { // This means the user fully stopped recording (not a pause)
            if didPauseDuringRecording {
                // If there were pauses, merge all segments
                if !videoSegments.isEmpty {
                    mergeVideoSegments()
                } else {
                    print("Unexpected: Recording stopped with didPauseDuringRecording true but no segments. This should not happen if recording was just stopped.")
                }
            } else {
                // No pauses, save the single segment directly
                print("Continuous recording stopped. Saving single video: \(outputFileURL.path)")
                self.videoURL = outputFileURL
                self.recorderdURL = outputFileURL // For gallery preview
                UISaveVideoAtPathToSavedPhotosAlbum(outputFileURL.path, nil, nil, nil) // Save to Photos

                if let videoVC = self.storyboard?.instantiateViewController(withIdentifier: "VideoViewController") as? VideoViewController {
                    videoVC.videoURL = outputFileURL
                    self.navigationController?.pushViewController(videoVC, animated: true)
                }
                // Clear segments as this was a single, non-merged video
                self.videoSegments.removeAll()
            }
            // Reset the flag for the next recording session
            didPauseDuringRecording = false
        }
        // IMPORTANT: videoSegments.removeAll() should NOT be here.
        // It must only happen after mergeVideoSegments() successfully completes its export.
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

        for url in videoSegments {
            let asset = AVURLAsset(url: url)
            assetsToMerge.append(asset)

            dispatchGroup.enter()
            asset.loadValuesAsynchronously(forKeys: ["tracks", "duration"]) {
                defer { dispatchGroup.leave() }

                var error: NSError?
                let tracksStatus = asset.statusOfValue(forKey: "tracks", error: &error)
                let durationStatus = asset.statusOfValue(forKey: "duration", error: &error)

                if tracksStatus == .failed || durationStatus == .failed {
                    print("Failed to load tracks/duration for asset at \(url.lastPathComponent): \(error?.localizedDescription ?? "Unknown error")")
                } else if tracksStatus == .loaded && durationStatus == .loaded {
                    print("Successfully loaded tracks/duration for asset at \(url.lastPathComponent).")
                }
            }
        }

        dispatchGroup.notify(queue: .main) { [weak self] in
            guard let self = self else { return }

            let validAssetsToMerge = assetsToMerge.filter { asset in
                let tracksLoaded = asset.statusOfValue(forKey: "tracks", error: nil) == .loaded
                let durationLoaded = asset.statusOfValue(forKey: "duration", error: nil) == .loaded
                if !tracksLoaded || !durationLoaded {
                    print("Skipping asset at \(asset.url.lastPathComponent) due to failed loading.")
                }
                return tracksLoaded && durationLoaded
            }

            guard !validAssetsToMerge.isEmpty else {
                print("No valid assets to merge after loading. Cannot merge.")
                self.videoSegments.forEach { url in // Clean up any potentially partially loaded files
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

            guard let compositionVideoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
                  let compositionAudioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
                print("Failed to create mutable composition tracks.")
                self.videoSegments.removeAll() // Clear segments as we can't merge
                self.didPauseDuringRecording = false
                return
            }

            var maxNaturalSize = CGSize.zero

            for asset in validAssetsToMerge {
                if let assetVideoTrack = asset.tracks(withMediaType: .video).first {
                    do {
                        let timeRange = CMTimeRangeMake(start: .zero, duration: assetVideoTrack.timeRange.duration)
                        try compositionVideoTrack.insertTimeRange(timeRange, of: assetVideoTrack, at: currentTime)

                        let instruction = AVMutableVideoCompositionInstruction()
                        instruction.timeRange = CMTimeRangeMake(start: currentTime, duration: assetVideoTrack.timeRange.duration)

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

                        // Apply the segment's transform. This is crucial for correct orientation.
                        layerInstruction.setTransform(transform, at: currentTime)

                        instruction.layerInstructions = [layerInstruction]
                        instructions.append(instruction)

                    } catch {
                        print("Error inserting video track from \(asset.url.lastPathComponent): \(error.localizedDescription)")
                        // Consider what to do here: skip this segment or fail the whole merge?
                        // For now, it will likely lead to an incomplete merge.
                    }
                } else {
                    print("No video track found for asset at \(asset.url.lastPathComponent).")
                }

                if let assetAudioTrack = asset.tracks(withMediaType: .audio).first {
                    do {
                        try compositionAudioTrack.insertTimeRange(CMTimeRangeMake(start: .zero, duration: assetAudioTrack.timeRange.duration),
                                                                  of: assetAudioTrack,
                                                                  at: currentTime)
                    } catch {
                        print("Error inserting audio track from \(asset.url.lastPathComponent): \(error.localizedDescription)")
                    }
                } else {
                    print("No audio track found for asset at \(asset.url.lastPathComponent).")
                }
                currentTime = CMTimeAdd(currentTime, asset.duration)
            }

            if !instructions.isEmpty {
                videoComposition.instructions = instructions
                videoComposition.renderSize = maxNaturalSize
                videoComposition.frameDuration = CMTimeMake(value: 1, timescale: 30) // Assuming 30 FPS
                print("Video composition created with render size: \(videoComposition.renderSize) and \(videoComposition.instructions.count) instructions.")
            } else {
                print("No instructions generated, something went wrong with track processing. Cannot merge.")
                self.videoSegments.forEach { url in // Clean up if merge can't proceed
                    try? FileManager.default.removeItem(at: url)
                }
                self.videoSegments.removeAll()
                self.didPauseDuringRecording = false
                return
            }

            guard let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
                print("Failed to create export session.")
                self.videoSegments.forEach { url in // Clean up if merge can't proceed
                    try? FileManager.default.removeItem(at: url)
                }
                self.videoSegments.removeAll()
                self.didPauseDuringRecording = false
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
                        self.videoURL = outputURL
                        self.recorderdURL = outputURL
                        UISaveVideoAtPathToSavedPhotosAlbum(outputURL.path, nil, nil, nil)

                        self.videoSegments.forEach { url in
                            do {
                                try FileManager.default.removeItem(at: url)
                                print("Deleted temporary segment file: \(url.lastPathComponent)")
                            } catch {
                                print("Error deleting temporary segment file: \(error.localizedDescription)")
                            }
                        }
                        self.videoSegments.removeAll()
                        self.didPauseDuringRecording = false

                        if let videoVC = self.storyboard?.instantiateViewController(withIdentifier: "VideoViewController") as? VideoViewController {
                            videoVC.videoURL = outputURL
                            self.navigationController?.pushViewController(videoVC, animated: true)
                        }
                    case .failed:
                        if let error = exportSession.error as NSError? {
                            print("Video merging failed: \(error.localizedDescription), UserInfo: \(error.userInfo)")

                        }
                        self.videoSegments.forEach { url in 
                            try? FileManager.default.removeItem(at: url)
                        }
                        self.videoSegments.removeAll()
                        self.didPauseDuringRecording = false
                    case .cancelled:
                        print("Video merging cancelled.")
                        self.videoSegments.forEach { url in // Clean up remaining segments on cancel
                            try? FileManager.default.removeItem(at: url)
                        }
                        self.videoSegments.removeAll()
                        self.didPauseDuringRecording = false
                    default:
                        print("Video merging status: \(exportSession.status.rawValue)")
                        break
                    }
                }
            }
        }
    }
}

extension CameraViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    @objc func openGallary(tapgestureRecognizer: UITapGestureRecognizer) {
        if !imgArr.isEmpty {
            if let nextVC = storyboard?.instantiateViewController(withIdentifier: "PhotoCollectionViewController") as? PhotoCollectionViewController {
                nextVC.receivedImages = imgArr
                self.navigationController?.pushViewController(nextVC, animated: true)
                return
            }
        }
        if let videoURL = recorderdURL {
            if let videoVC = storyboard?.instantiateViewController(withIdentifier: "VideoViewController") as? VideoViewController {
                videoVC.videoURL = videoURL
                self.navigationController?.pushViewController(videoVC, animated: true)
            }
        }
    }

    func setupGesture() {
        let gesture = UITapGestureRecognizer(target: self, action: #selector(openGallary(tapgestureRecognizer:)))
        self.btnimageView.addGestureRecognizer(gesture)
        self.btnimageView.isUserInteractionEnabled = true
    }
}

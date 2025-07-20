import UIKit
import AVFoundation
import MobileCoreServices

class CameraViewController: UIViewController, GallaryViewControllerDelegate, AVCaptureFileOutputRecordingDelegate {

    func didSaveVideo(url: URL) {
        // This function body is intentionally left empty as per the original snippet,
        // assuming 'recordedVideos' array is managed elsewhere upon video save/merge.
    }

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
        setupGesture()
        setUpCapyureSession()
        setupDevice()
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
        do {
            let captureDeviceInput = try AVCaptureDeviceInput(device: currentCamera!)

            for input in captureSession.inputs {
                captureSession.removeInput(input)
            }
            for output in captureSession.outputs {
                captureSession.removeOutput(output)
            }

            if captureSession.canAddInput(captureDeviceInput) {
                captureSession.addInput(captureDeviceInput)
            } else {
                print("Failed to add video input.")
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
        view.bringSubviewToFront(btnBack)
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
        if btnTap {
            if let photoOutput = photoOutput {
                let photoSettings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
                photoSettings.isHighResolutionPhotoEnabled = true
                photoSettings.flashMode = flashon ? .on : .off
                photoOutput.isHighResolutionCaptureEnabled = true
                photoOutput.capturePhoto(with: photoSettings, delegate: self)
            } else {
                print("photoOutput is nil, cannot capture photo.")
            }
        } else {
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

        if btnTap {
            captureSession.beginConfiguration()
            for input in captureSession.inputs {
                if let deviceInput = input as? AVCaptureDeviceInput {
                    captureSession.removeInput(deviceInput)
                    break
                }
            }

            currentCamera = (currentCamera?.position == .back) ? frontCamera : backCamera
            if let newInput = try? AVCaptureDeviceInput(device: currentCamera!) {
                if captureSession.canAddInput(newInput) {
                    captureSession.addInput(newInput)
                }
            }
            captureSession.commitConfiguration()
            btnReload.image = UIImage(named: "cameraRotate")
        } else {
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
                } else {
                    captureSession.beginConfiguration()
                    for input in captureSession.inputs {
                        if let currentInput = input as? AVCaptureDeviceInput {
                            captureSession.removeInput(currentInput)
                            break
                        }
                    }
                    currentCamera = (currentCamera?.position == .back) ? frontCamera : backCamera
                    if let newInput = try? AVCaptureDeviceInput(device: currentCamera!) {
                        if captureSession.canAddInput(newInput) {
                            captureSession.addInput(newInput)
                        }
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
}

extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: (any Error)?) {
        guard error == nil else {
            print("Error capturing photo: \(error)")
            return
        }

        guard let imageData = photo.fileDataRepresentation(), let capturedImage = UIImage(data: imageData) else {
            print("Failed to convert Image data to image")
            return
        }

        UIImageWriteToSavedPhotosAlbum(capturedImage, nil, nil, nil)
        print("Photo captured successfully!")
        btnimageView.image = capturedImage
        imgArr.append(capturedImage)

        if flashon {
            if let device = currentCamera, device.hasTorch {
                do {
                    try device.lockForConfiguration()
                    device.torchMode = .off
                    device.unlockForConfiguration()
                    flashimgView.image = UIImage(named: "flash-off")
                    flashon = false
                } catch {
                    print("Error turning off torch after photo capture: \(error)")
                }
            }
        }
    }

    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: (any Error)?) {
        if let error = error {
            print("Error recording video: \(error)")
            return
        }

        print("Video segment recorded to: \(outputFileURL.lastPathComponent)")

        if isRecording || isPaused {
            videoSegments.append(outputFileURL)
            print("Segment added to array for merging. Total segments: \(videoSegments.count)")
        }

        if !isRecording && !isPaused {
            if didPauseDuringRecording {
                if !videoSegments.isEmpty {
                    mergeVideoSegments()
                } else {
                    print("Unexpected: Recording stopped with didPauseDuringRecording true but no segments. This should not happen if recording was just stopped.")
                }
            } else {
                print("Continuous recording stopped. Saving single video: \(outputFileURL.path)")
                // Instead of only using self.videoURL/recorderdURL, add to the main array
                self.recordedVideos.append(outputFileURL)
                UISaveVideoAtPathToSavedPhotosAlbum(outputFileURL.path, nil, nil, nil)

                // Navigate to VideoCollectionViewController after a single video is saved
                if let videoCollectionVC = self.storyboard?.instantiateViewController(withIdentifier: "VideoCollectionViewController") as? VideoCollectionViewController {
                    videoCollectionVC.videoURLs = self.recordedVideos // Pass all recorded videos
                    self.navigationController?.pushViewController(videoCollectionVC, animated: true)
                }

                self.videoSegments.removeAll()
                didPauseDuringRecording = false
            }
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

            guard let compositionVideoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
                  let compositionAudioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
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

                        layerInstruction.setTransform(transform, at: currentTime)
                        instruction.layerInstructions = [layerInstruction]
                        instructions.append(instruction)
                    } catch {
                        print("Error inserting video track from \(asset.url.lastPathComponent): \(error.localizedDescription)")
                    }
                } else {
                    print("No video track found for asset at \(asset.url.lastPathComponent).")
                }

                if let assetAudioTrack = asset.tracks(withMediaType: .audio).first {
                    do {
                        try compositionAudioTrack.insertTimeRange(CMTimeRangeMake(start: .zero, duration: assetAudioTrack.timeRange.duration), of: assetAudioTrack, at: currentTime)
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
                videoComposition.frameDuration = CMTimeMake(value: 1, timescale: 30)
                print("Video composition created with render size: \(videoComposition.renderSize) and \(videoComposition.instructions.count) instructions.")
            } else {
                print("No instructions generated, something went wrong with track processing. Cannot merge.")
                self.videoSegments.forEach { url in
                    try? FileManager.default.removeItem(at: url)
                }
                self.videoSegments.removeAll()
                self.didPauseDuringRecording = false
                return
            }

            guard let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
                print("Failed to create export session.")
                self.videoSegments.forEach { url in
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
                        // Add merged video to the main array
                        self.recordedVideos.append(outputURL)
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

                        // Navigate to VideoCollectionViewController after merge
                        if let videoCollectionVC = self.storyboard?.instantiateViewController(withIdentifier: "VideoCollectionViewController") as? VideoCollectionViewController {
                            videoCollectionVC.videoURLs = self.recordedVideos // Pass all recorded videos
                            self.navigationController?.pushViewController(videoCollectionVC, animated: true)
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
                        self.videoSegments.forEach { url in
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
        if !recordedVideos.isEmpty {
            if let videoCollectionVC = storyboard?.instantiateViewController(withIdentifier: "VideoCollectionViewController") as? VideoCollectionViewController {
                videoCollectionVC.videoURLs = recordedVideos // Pass all recorded videos
                self.navigationController?.pushViewController(videoCollectionVC, animated: true)
                return
            }
        }

        if !imgArr.isEmpty {
            if let nextVC = storyboard?.instantiateViewController(withIdentifier: "PhotoCollectionViewController") as? PhotoCollectionViewController {
                nextVC.receivedImages = imgArr
                self.navigationController?.pushViewController(nextVC, animated: true)
                return
            }
        }

        if recordedVideos.isEmpty && imgArr.isEmpty {
            print("No photos or videos recorded yet to open gallery.")
        }
    }

    func setupGesture() {
        let gesture = UITapGestureRecognizer(target: self, action: #selector(openGallary(tapgestureRecognizer:)))
        self.btnimageView.addGestureRecognizer(gesture)
        self.btnimageView.isUserInteractionEnabled = true
    }
}

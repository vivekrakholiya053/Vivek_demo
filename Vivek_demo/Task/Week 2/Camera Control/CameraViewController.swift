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
                    flashon = false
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
                        if let error = exportSession.error as NSError? {
                            print("Video merging failed: \(error.localizedDescription), UserInfo: \(error.userInfo)")
                        }
                        self.cleanupTemporaryFiles() // Clean up on failure
                    case .cancelled:
                        print("Video merging cancelled.")
                        self.cleanupTemporaryFiles() // Clean up on cancel
                    default:
                        print("Video merging status: \(exportSession.status.rawValue)")
                        break
                    }
                }
            }
        }
    }
    
    func cleanupTemporaryFiles() {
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
        if !recordedVideos.isEmpty {
            if let videoCollectionVC = storyboard?.instantiateViewController(withIdentifier: "VideoCollectionViewController") as? VideoCollectionViewController {
                videoCollectionVC.videoURLs = recordedVideos
                self.navigationController?.pushViewController(videoCollectionVC, animated: true)
                return
            }
        }
        
        print("No photos or videos recorded yet to open gallery.")
        let alert = UIAlertController(title: "No Media", message: "Capture some photos or videos first!", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    func setupGesture() {
        btnimageView.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(openGallary))
        btnimageView.addGestureRecognizer(tapGesture)
    }
}

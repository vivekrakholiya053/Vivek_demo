import UIKit
import AVFoundation

protocol VideoViewControllerDelegate: AnyObject {
    func didSaveVideo(url: URL)
}

class VideoViewController: UIViewController {

    @IBOutlet weak var videoView: UIView!
    @IBOutlet weak var playButton: UIButton!
    @IBOutlet weak var pauseButton: UIButton!
    
    var playerLayer : AVPlayerLayer?
    var player : AVPlayer?
    var videoURL : URL?
    weak var delegate: VideoViewControllerDelegate?

    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupView()
        playVideo()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player?.pause()
        player = nil
        playerLayer?.removeFromSuperlayer()
        playerLayer = nil
    }

    func setupView() {
        playButton.layer.cornerRadius = 25
        playButton.isHidden = true // Initially hide play button, as video plays on load
        pauseButton.layer.cornerRadius = 25 // Assuming you want a consistent style
    }
    
    func playVideo() {
        guard let videoURL = videoURL else { return }

        player = AVPlayer(url: videoURL)
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.frame = videoView.bounds
        playerLayer?.videoGravity = .resizeAspect
        videoView.layer.addSublayer(playerLayer!)
        player?.play()
        view.bringSubviewToFront(playButton) // Ensure buttons are on top of the video layer
        view.bringSubviewToFront(pauseButton)
    }
    
    @IBAction func btnPlay(_ sender: UIButton) {
        player?.play()
        playButton.isHidden = true
        pauseButton.isHidden = false
    }
    
    @IBAction func btnPause(_ sender: UIButton) {
        player?.pause()
        playButton.isHidden = false
        pauseButton.isHidden = true
    }
    
//    @IBAction func btnSave(_ sender: UIButton) {
//        guard let url = videoURL else { return }
//        
//        // Save video to Photos library
//        UISaveVideoAtPathToSavedPhotosAlbum(url.path, nil, nil, nil)
//        
//        // Inform the delegate
//        delegate?.didSaveVideo(url: url)
//        
//        // Pop back to the previous view controller
//        navigationController?.popViewController(animated: true)
//    }
//    
//    @IBAction func btnCancel(_ sender: UIButton) {
//        self.dismiss(animated: true)
//        // Similar to GallaryViewController, use popToViewController for better navigation
//        if let cameraVC = self.navigationController?.viewControllers.first(where: { $0 is CameraViewController }) {
//            self.navigationController?.popToViewController(cameraVC, animated: true)
//        } else {
//            self.navigationController?.popViewController(animated: true)
//        }
//    }
    
}

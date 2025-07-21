import UIKit
import AVFoundation // Import AVFoundation for AVPlayer and AVPlayerLayer

class VideoPlayerViewController: UIViewController {
    
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var btnPlay: UIButton!
    
    var videoURL: URL?
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    
    var videoOn = true
    override func viewDidLoad() {
        super.viewDidLoad()
        setupVideoPlayer()

        
    }
    
   
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = contentView.bounds
    }
    
    private func setupVideoPlayer() {
        guard let url = videoURL else {
            print("Video URL is nil. Cannot set up player.")
            return
        }
        
        player = AVPlayer(url: url)
        playerLayer = AVPlayerLayer(player: player)
        
        playerLayer?.videoGravity = .resizeAspectFill
        
        if let playerLayer = playerLayer {
            contentView.layer.addSublayer(playerLayer)
        }
        
        NotificationCenter.default.addObserver(self,selector: #selector(playerDidFinishPlaying),name: .AVPlayerItemDidPlayToEndTime,                             object: player?.currentItem)
        player?.play()

        let taponPlayer = UITapGestureRecognizer(target: self, action: #selector(tapOnPlayer(sender: )))
        taponPlayer.numberOfTapsRequired = 1
        taponPlayer.numberOfTouchesRequired = 1
        contentView.addGestureRecognizer(taponPlayer)

    }
    @objc func tapOnPlayer(sender:UITapGestureRecognizer)
    {
        if videoOn{
            player?.pause()
        }
        else{
            player?.play()
        }
        videoOn.toggle()
    }
    
    @objc func playerDidFinishPlaying(note: Notification) {
        print("Video finished playing.")
        player?.seek(to: .zero)
    }
    
 
}

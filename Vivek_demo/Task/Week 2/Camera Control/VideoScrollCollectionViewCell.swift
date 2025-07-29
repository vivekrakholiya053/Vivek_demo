import UIKit
import AVFoundation

class VideoScrollCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var containerView: UIView!
    
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    var videoOn = true

    override func prepareForReuse() {
        super.prepareForReuse()
        player?.pause()
        playerLayer?.removeFromSuperlayer()
        player = nil
        playerLayer = nil
    }

    func configurePlayer(with url: URL) {
        player = AVPlayer(url: url)
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.videoGravity = .resizeAspectFill

        if let layer = playerLayer {
            containerView.layer.addSublayer(layer)
        }

        player?.play()
        
        NotificationCenter.default.addObserver(self, selector: #selector(loopVideo), name: .AVPlayerItemDidPlayToEndTime, object: player?.currentItem)
        
        let taponPlayer = UITapGestureRecognizer(target: self, action: #selector(tapOnPlayer(sender: )))
        taponPlayer.numberOfTapsRequired = 1
        taponPlayer.numberOfTouchesRequired = 1
        contentView.addGestureRecognizer(taponPlayer)
    }

    @objc func tapOnPlayer(sender: UITapGestureRecognizer) {
        if videoOn {
            player?.pause()
        } else {
            player?.play()
        }
        videoOn.toggle()
    }

    @objc private func loopVideo() {
        player?.seek(to: .zero)
        player?.play()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = containerView.bounds
    }
}

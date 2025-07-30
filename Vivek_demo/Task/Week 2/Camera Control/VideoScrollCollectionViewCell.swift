import UIKit
import AVFoundation

class VideoScrollCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var containerView: UIView!

    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    var videoOn = true

    override func prepareForReuse() {
        super.prepareForReuse()
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: player?.currentItem)
        player?.pause()
        playerLayer?.removeFromSuperlayer()
        player = nil
        playerLayer = nil
        videoOn = true
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = containerView.bounds
    }

    func configurePlayer(with url: URL) {
        guard player == nil else { return }

        player = AVPlayer(url: url)
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.videoGravity = .resizeAspectFill

        if let layer = playerLayer {
            containerView.layer.addSublayer(layer)
            containerView.layoutIfNeeded()
            layer.frame = containerView.bounds
            layer.masksToBounds = true
        }

        player?.play()

        NotificationCenter.default.addObserver(self, selector: #selector(loopVideo), name: .AVPlayerItemDidPlayToEndTime, object: player?.currentItem)

        if contentView.gestureRecognizers == nil || contentView.gestureRecognizers?.isEmpty == true {
            let taponPlayer = UITapGestureRecognizer(target: self, action: #selector(tapOnPlayer(sender: )))
            taponPlayer.numberOfTapsRequired = 1
            taponPlayer.numberOfTouchesRequired = 1
            contentView.addGestureRecognizer(taponPlayer)
        }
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

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

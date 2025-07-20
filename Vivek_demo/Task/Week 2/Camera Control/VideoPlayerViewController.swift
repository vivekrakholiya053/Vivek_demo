import UIKit
import AVKit

class VideoPlayerViewController: UIViewController {

    var videoURL: URL?

    override func viewDidLoad() {
        super.viewDidLoad()

        if let url = videoURL {
            let player = AVPlayer(url: url)

            let playerViewController = AVPlayerViewController()
            playerViewController.player = player

            self.present(playerViewController, animated: true) {
                player.play()
            }
        } else {
            print("Video URL is nil.")
        }
    }
    

}

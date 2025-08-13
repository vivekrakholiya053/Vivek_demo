//
//  AudioViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 13/08/25.
//

import UIKit
import AVFoundation

class AudioViewController: UIViewController {

    var player:AVPlayer?
    var playerItem:AVPlayerItem?
    fileprivate let seekDuration: Float64 = 10

    @IBOutlet weak var btnPlay: UIButton!
    @IBOutlet weak var playBackSlider: UISlider!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        if let path = Bundle.main.path(forResource: "lalPari", ofType: "mp3") {
            let url = URL(fileURLWithPath: path)
            playerItem = AVPlayerItem(url: url)
        }

        player = AVPlayer(playerItem: playerItem)
        playBackSlider.minimumValue = 0
        
        let duration : CMTime = playerItem!.asset.duration
        let seconds : Float64 = CMTimeGetSeconds(duration)
        
        playBackSlider.maximumValue = Float(seconds)
        playBackSlider.isContinuous = true
        
        player!.addPeriodicTimeObserver(forInterval: CMTimeMakeWithSeconds(1, preferredTimescale: 1), queue: DispatchQueue.main) { (CMTime) -> Void in
        if self.player!.currentItem?.status == .readyToPlay {
          let time : Float64 = CMTimeGetSeconds(self.player!.currentTime());
            self.playBackSlider.value = Float ( time );
 
        }

          let playbackLikelyToKeepUp = self.player?.currentItem?.isPlaybackLikelyToKeepUp
          if playbackLikelyToKeepUp == false {
              print("IsBuffering")
              self.btnPlay.isHidden = true
          } else {
                  print("Buffering completed")
              self.btnPlay.isHidden = false
          }
        }
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func playButton(_ sender: Any) {
      print("Play button")
      if player?.rate == 0 {
        player!.play()
          self.btnPlay.isHidden = true
          btnPlay.setImage(UIImage(named: "pause.circle.fill"), for: UIControl.State.normal)
      } else {
        player!.pause()
          btnPlay.setImage(UIImage(named: "play.circle.fill"), for: UIControl.State.normal)
      }
    }
    
}

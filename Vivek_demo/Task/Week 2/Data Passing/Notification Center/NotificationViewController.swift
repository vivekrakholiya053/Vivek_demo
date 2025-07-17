//
//  NotificationViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class NotificationViewController: UIViewController {
    
    @IBOutlet weak var imgView: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        NotificationCenter.default.addObserver(self, selector: #selector(Play(notification: )), name: .play, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(Pause(notification: )), name: .pause, object: nil)
        
    }
    @objc func Play(notification : Notification)
    
    {
        imgView.image = UIImage(named: "play")
    }
    
    @objc func Pause(notification : Notification)
    
    {
        imgView.image = UIImage(named: "pause")
    }
        @IBAction func btnHome(_ sender: UIButton) {
        let home1Vc = self.storyboard?.instantiateViewController(withIdentifier: "Notification2ViewController") as! Notification2ViewController
        
        self.navigationController?.pushViewController(home1Vc, animated: true)
    }
    
    
}

extension Notification.Name

{
    
    static let play = Notification.Name("Play")
    
    static let pause = Notification.Name("Pause")
    
}

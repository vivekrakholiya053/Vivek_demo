//
//  NotificationViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class NotificationViewController: UIViewController {
    
    
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var imgView: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)
        NotificationCenter.default.addObserver(self, selector: #selector(Play(notification: )), name: .play, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(Pause(notification: )), name: .pause, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(passData(notification: )), name: .dict, object: nil)
        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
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
    
    @objc func passData(notification:Notification)
    {
        if let userInfo = notification.userInfo!["UserInfo"] as? [String:String]
        {
            lblName.text = userInfo["name"]
            lblEmail.text = userInfo["Email"]
        }
    }
}

extension Notification.Name
{
    static let play = Notification.Name("Play")
    static let pause = Notification.Name("Pause")
    static let dict = Notification.Name("dictionary")
}

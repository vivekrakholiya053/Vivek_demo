//
//  Notification2ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class Notification2ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnPlay(_ sender: UIButton) {
        NotificationCenter.default.post(name: .play, object: nil)
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnPause(_ sender: UIButton) {
        NotificationCenter.default.post(name: .pause, object: nil)
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnPassData(_ sender: UIButton) {
        let dict = ["userInfo" : ["name":"vivek","email":"vivek@gmail.com"]]
        
        NotificationCenter.default.post(name: .dict, object: nil, userInfo: dict)
        self.navigationController?.popViewController(animated: true)

    }
    
}

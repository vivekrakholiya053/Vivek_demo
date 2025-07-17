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

    }
    

    @IBAction func btnPlay(_ sender: UIButton) {
        NotificationCenter.default.post(name: .play, object: nil)
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnPause(_ sender: UIButton) {
        NotificationCenter.default.post(name: .pause, object: nil)
        self.navigationController?.popViewController(animated: true)
    }
}

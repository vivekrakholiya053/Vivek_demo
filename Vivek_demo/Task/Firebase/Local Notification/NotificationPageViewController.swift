//
//  NotificationPageViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 18/08/25.
//

import UIKit

class NotificationPageViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

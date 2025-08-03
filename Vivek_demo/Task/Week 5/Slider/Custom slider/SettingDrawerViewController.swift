//
//  SettingDrawerViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 02/08/25.
//

import UIKit

class SettingDrawerViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    

    @IBAction func btnDrawer(_ sender: UIButton) {
        if let parentVC = self.parent(ofType: CustomSliderViewController.self),
              let menu = parentVC.menu {
               parentVC.present(menu, animated: true)
           } else {
               print("❌ Could not find parent menu controller")
           }
    }
    

}

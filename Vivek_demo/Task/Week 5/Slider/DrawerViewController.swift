//
//  DrawerViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 02/08/25.
//

import UIKit

class DrawerViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnInbuilt(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "SliderViewController", bundle: nil)
        if let emailVC = storyboard.instantiateViewController(withIdentifier: "SliderViewController") as? SliderViewController
        {
            self.navigationController?.pushViewController(emailVC, animated: true)
        }
    }
    

    @IBAction func btnCustom(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "CustomSliderViewController", bundle: nil)
        if let emailVC = storyboard.instantiateViewController(withIdentifier: "CustomSliderViewController") as? CustomSliderViewController
        {
            self.navigationController?.pushViewController(emailVC, animated: true)
        }
    }
}

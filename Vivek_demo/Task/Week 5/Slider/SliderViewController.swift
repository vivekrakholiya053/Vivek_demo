//
//  SliderViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 27/07/25.
//

import UIKit

class SliderViewController: UIViewController {

    @IBOutlet weak var lblValue: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()

       
    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func slider(_ sender: UISlider) {
        lblValue.text = "Value is :- \(Int(sender.value))"
    }
    
}

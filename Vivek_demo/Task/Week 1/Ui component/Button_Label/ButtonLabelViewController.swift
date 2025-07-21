//
//  ButtonLabelViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class ButtonLabelViewController: UIViewController {

    @IBOutlet weak var lbl: UILabel!
    var count : Int = 0
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Button / Label"

    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnIncrement(_ sender: UIButton) {
        count += 1
        lbl.text = "Value = \(count)"
    }
    
    @IBAction func btnReset(_ sender: UIButton) {
        count = 0
        lbl.text = "Value = \(count)"
    }
    
}

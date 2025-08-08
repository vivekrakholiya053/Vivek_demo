//
//  switch_stepperViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class switch_stepperViewController: UIViewController {

    @IBOutlet weak var lbl: UILabel!
    @IBOutlet weak var myStepper: UIStepper!
    @IBOutlet weak var mySwitch: UISwitch!
    
    @IBOutlet weak var tabbar: UITabBar!
    @IBOutlet weak var mySlider: UISlider!
    override func viewDidLoad() {
        super.viewDidLoad()

        myStepper.minimumValue = 0
        myStepper.maximumValue = 10
        myStepper.value = 0
        
        
    }


    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSwitch(_ sender: UISwitch) {
        
        if mySwitch.isOn{
            lbl.text = "switch is on"
        }
        else{
            lbl.text = "switch is off"

        }
    }
    @IBAction func btnStepper(_ sender: UIStepper) {
       
        lbl.text = "Stepper value is = \(Int(sender.value))"
    }
    
    @IBAction func slider(_ sender: UISlider) {
        lbl.text = "Slider value is = \(Int(sender.value))"

    }
    
    
}

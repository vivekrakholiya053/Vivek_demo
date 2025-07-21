//
//  switch_stepperViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class switch_stepperViewController: UIViewController, UITabBarDelegate {

    @IBOutlet weak var lbl: UILabel!
    @IBOutlet weak var myStepper: UIStepper!
    @IBOutlet weak var mySwitch: UISwitch!
    
    @IBOutlet weak var tabbar: UITabBar!
    @IBOutlet weak var lbl2: UILabel!
    @IBOutlet weak var mySlider: UISlider!
    override func viewDidLoad() {
        super.viewDidLoad()

        myStepper.minimumValue = 0
        myStepper.maximumValue = 10
        myStepper.value = 0
        
        tabbar.delegate = self
        
    }


    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSwitch(_ sender: UISwitch) {
        
        if mySwitch.isOn{
            view.backgroundColor = .darkGray
            lbl.text = "switch is on"
        }
        else{
            view.backgroundColor = .white
            lbl.text = "switch is off"

        }
    }
    @IBAction func btnStepper(_ sender: UIStepper) {
       
        lbl.text = "Value is = \(Int(sender.value))"
    }
    
    @IBAction func slider(_ sender: UISlider) {
        lbl.text = "Value is \(Int(sender.value))"

    }
    
    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        if item.tag == 0
        {
            lbl2.text = "Favorite is clicked"
        }
        else if item.tag == 1
        {
            lbl2.text = "More is clicked"
        }
        else if item.tag == 2
        {
            lbl2.text = "Contacts is clicked"
        }
        else if item.tag == 3
        {
            lbl2.text = "History is clicked"
        }
    }
}

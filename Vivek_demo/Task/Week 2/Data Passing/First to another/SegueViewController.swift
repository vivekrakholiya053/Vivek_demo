//
//  SegueViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 11/07/25.
//

import UIKit

class SegueViewController: UIViewController {

   
    @IBOutlet weak var lblCity: UILabel!
    @IBOutlet weak var lblContactNo: UILabel!
    @IBOutlet weak var lblName: UILabel!
    
    var name : String = ""
    var contactNo : String = ""
    var city : String = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        lblName.text = "Name = \(name)"
        lblContactNo.text = "Contact No = \(contactNo)"
        lblCity.text = "City = \(city)"
    }
    

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    

}

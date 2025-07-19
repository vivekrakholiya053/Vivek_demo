//
//  ToViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 07/07/25.
//

import UIKit

class ToViewController: UIViewController {

    @IBOutlet weak var lblName: UILabel!

    @IBOutlet weak var lblContactNo: UILabel!
    @IBOutlet weak var lblCity: UILabel!
    var Name : String = ""
    var contactNo : String = ""
    var city : String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        lblName.text = "Name = \(Name)"
        lblContactNo.text = "Contact No = \(contactNo)"
        lblCity.text = "City = \(city)"

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
   

}

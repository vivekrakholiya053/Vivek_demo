//
//  InstanceViewController.swift
//  Passing_data
//
//  Created by Rakholiya vivek on 12/07/25.
//

import UIKit

class InstanceViewController: UIViewController {

    
    @IBOutlet weak var lblCity: UILabel!
    @IBOutlet weak var lblContactNo: UILabel!
    @IBOutlet weak var lblName: UILabel!
    
    var name : String = ""
    var contactNo : String = ""
    var city : String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        lblName.text = "Name = \(name)"
        lblContactNo.text = "Contact No = \(contactNo)"
        lblCity.text = "City = \(city)"

    }
    

   
}

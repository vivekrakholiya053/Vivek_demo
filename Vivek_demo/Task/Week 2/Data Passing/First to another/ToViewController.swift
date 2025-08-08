//
//  ToViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 07/07/25.
//

import UIKit

class ToViewController: UIViewController {

    @IBOutlet weak var lblName: UITextField!
    @IBOutlet weak var lblContactNo: UITextField!
    @IBOutlet weak var lblCity: UITextField!
    
    var Name : String = ""
    var contactNo : String = ""
    var city : String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        lblName.text = "\(Name)"
        lblContactNo.text = "\(contactNo)"
        lblCity.text = "\(city)"

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
   

}

//
//  SingletonViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 11/07/25.
//

import UIKit

class SingletonViewController: UIViewController {

    
    @IBOutlet weak var lblCity: UILabel!
    @IBOutlet weak var lblContactNo: UILabel!
    @IBOutlet weak var lblName: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        lblName.text = "Name = \(Singleton.sharedInstance.name)"
        lblContactNo.text = "Contact No = \(Singleton.sharedInstance.contactNo)"
        lblCity.text = "City = \(Singleton.sharedInstance.city)"
    }
    

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

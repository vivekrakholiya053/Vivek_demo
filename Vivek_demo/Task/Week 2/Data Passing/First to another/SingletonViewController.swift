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

        lblName.text = Singleton.sharedInstance.name
        lblContactNo.text = Singleton.sharedInstance.contactNo
        lblCity.text = Singleton.sharedInstance.city
    }
    


}

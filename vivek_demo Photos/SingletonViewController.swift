//
//  SingletonViewController.swift
//  Passing_data
//
//  Created by Rakholiya vivek on 12/07/25.
//

import UIKit

class SingletonViewController: UIViewController {

    @IBOutlet weak var lblContactNo: UILabel!
    @IBOutlet weak var lblCity: UILabel!
    @IBOutlet weak var lblName: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        lblName.text = Singleton.sharedInstance.name
        lblContactNo.text = Singleton.sharedInstance.contactNo
        lblCity.text = Singleton.sharedInstance.city
    }
    

}

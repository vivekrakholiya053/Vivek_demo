//
//  DelegateViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class DelegateViewController: UIViewController, dataPass {
    
    
    @IBOutlet weak var lblCity: UILabel!
    @IBOutlet weak var lblContactNo: UILabel!
    @IBOutlet weak var lblName: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)
        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnHome(_ sender: UIButton) {
        let homeVC = self.storyboard?.instantiateViewController(withIdentifier: "Delegate2ViewController") as? Delegate2ViewController
        homeVC?.delegate = self
        self.navigationController?.pushViewController(homeVC!, animated: true)
    }
    func dataPassing(name: String, contactNo: String, city: String) {
        lblName.text = "Name :- \(name)"
        lblContactNo.text = "ContactNo :- \(contactNo)"
        lblCity.text = "City :- \(city)"
    }
    
    
}

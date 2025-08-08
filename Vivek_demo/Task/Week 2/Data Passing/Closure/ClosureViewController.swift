//
//  ClosureViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class ClosureViewController: UIViewController {
    
    @IBOutlet weak var lblCity: UITextField!
    @IBOutlet weak var lblContactNo: UITextField!
    @IBOutlet weak var lblName: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnHome(_ sender: UIButton) {
        let closureVc = self.storyboard?.instantiateViewController(withIdentifier: "Closure2ViewController") as? Closure2ViewController
        closureVc?.completion = { dict in
            self.lblName.text = (dict["name"] as! String)
            self.lblContactNo.text = (dict["Contactno"] as! String)
            self.lblCity.text = (dict["city"] as! String)
            
        }
        self.navigationController?.pushViewController(closureVc!, animated: true)
    }
    
    
}

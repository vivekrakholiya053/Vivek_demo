//
//  ClosureViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class ClosureViewController: UIViewController {
    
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
        let closureVc = self.storyboard?.instantiateViewController(withIdentifier: "Closure2ViewController") as? Closure2ViewController
        closureVc?.completion = { dict in
            self.lblName.text = "Name :- "+(dict["name"] as! String)
            self.lblContactNo.text = "Contact No :- "+(dict["Contactno"] as! String)
            self.lblCity.text = "City :- "+(dict["city"] as! String)
            
        }
        self.navigationController?.pushViewController(closureVc!, animated: true)
    }
    
    
}

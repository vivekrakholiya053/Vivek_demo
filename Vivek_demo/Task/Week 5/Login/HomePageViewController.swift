//
//  HomePageViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 04/08/25.
//

import UIKit
import FBSDKLoginKit

class HomePageViewController: UIViewController {

    @IBOutlet weak var lblEmail: UILabel!
    var emailText : String = ""
    var btnLogout : Bool = true
    override func viewDidLoad() {
        super.viewDidLoad()

        lblEmail.text = emailText
    }
    

    @IBAction func btnLogout(_ sender: UIButton) {
        
        let loginmaneger = LoginManager()
        if btnLogout{
            loginmaneger.logOut()
            self.navigationController?.popViewController(animated: true)
            btnLogout = false
        }
        else{
            
        }
        
    }
    

}

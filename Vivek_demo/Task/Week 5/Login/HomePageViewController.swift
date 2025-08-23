//
//  HomePageViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 04/08/25.
//

import UIKit

class HomePageViewController: UIViewController {
    
    @IBOutlet weak var lblEmail: UILabel!
    var userEmail:String?
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        UserManager.shared.fetchLoggedInUserEmail { [weak self] email in
            guard let self = self else { return }
            
                if let fetchedEmail = email {
                    self.lblEmail.text = fetchedEmail
                } else {
                    self.lblEmail.text = "Email not found"
                }
            
        }
    }
    
    @IBAction func btnLogout(_ sender: UIButton) {
        UserManager.shared.logout()

//        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
//              let window = windowScene.windows.first else {
//            self.navigationController?.popToRootViewController(animated: true)
//            return
//        }

//        let storyboard = UIStoryboard(name: "LoginViewController", bundle: nil)
//        let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController") as! LoginViewController
        self.navigationController?.popViewController(animated: true)
//        let navigationController = UINavigationController(rootViewController: loginVC)
//        
//        window.rootViewController = navigationController
//        window.makeKeyAndVisible()
    }
}

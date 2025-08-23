//
//  GoogleHomeViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 05/08/25.
//

import UIKit
import GoogleSignIn

class GoogleHomeViewController: UIViewController {

    @IBOutlet weak var lblName: UILabel!
    var name : String = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.setNavigationBarHidden(true, animated: true)

        UserManager.shared.fetchLoggedInUserName { [weak self] name in
            guard let self = self else { return }
            
                if let fetchName = name {
                    self.lblName.text = fetchName
                } else {
                    self.lblName.text = "Username not found"
                }
            
        }
    }
    

    @IBAction func btnLogout(_ sender: UIButton) {
        GIDSignIn.sharedInstance.signOut()
//        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
//              let window = windowScene.windows.first else {
//            self.navigationController?.popToRootViewController(animated: true)
//            return
//        }
//
//        let storyboard = UIStoryboard(name: "LoginViewController", bundle: nil)
//        let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController")
//        let navigationController = UINavigationController(rootViewController: loginVC)
//        
//        window.rootViewController = navigationController
//        window.makeKeyAndVisible()
        
        self.navigationController?.popViewController(animated: true)

    }
    
}

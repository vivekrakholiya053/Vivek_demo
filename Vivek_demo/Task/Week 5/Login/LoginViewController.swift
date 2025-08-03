//
//  LoginViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 02/08/25.
//

import UIKit
import FacebookLogin

class LoginViewController: UIViewController,LoginButtonDelegate {

    @IBOutlet weak var btnFacebook: FBLoginButton!
    override func viewDidLoad() {
        super.viewDidLoad()

        if let token = AccessToken.current,!token.isExpired {
            
        }
        else{
            btnFacebook.permissions = ["public_profile", "email"]
            btnFacebook.delegate = self

        }
    }
    

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    func loginButton(_ loginButton: FBSDKLoginKit.FBLoginButton, didCompleteWith result: FBSDKLoginKit.LoginManagerLoginResult?, error: (any Error)?) {
        let token = result?.token?.tokenString
        let request = FBSDKLoginKit.GraphRequest(graphPath: "me", parameters: ["fields":"email,name"], tokenString: token, version: nil, httpMethod: .get)
        
        request.start { connection, result, error in
            print("\(result)")
        }
    }
    
    func loginButtonDidLogOut(_ loginButton: FBSDKLoginKit.FBLoginButton) {
        print("Logout")
    }

}



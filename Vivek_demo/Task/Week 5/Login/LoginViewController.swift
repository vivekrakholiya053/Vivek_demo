//
//  LoginViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 02/08/25.
//

import UIKit
import FBSDKCoreKit
import FBSDKLoginKit

class LoginViewController: UIViewController,LoginButtonDelegate {
    
    @IBOutlet weak var btnFacebook: FBLoginButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        btnFacebook.titleLabel?.textAlignment = .center
        btnFacebook.permissions = ["public_profile", "email"]
        btnFacebook.delegate = self

        if let token = AccessToken.current, !token.isExpired {
            let tokenString = token.tokenString
            let request = GraphRequest(graphPath: "me",
                                       parameters: ["fields": "email,name"],
                                       tokenString: tokenString,
                                       version: nil,
                                       httpMethod: .get)

            request.start { connection, result, error in
                if let error = error {
                    print("Graph Request Failed: \(error.localizedDescription)")
                    return
                }

                guard let userData = result as? [String: Any],
                      let email = userData["email"] as? String else {
                    print("Failed to get email from result: \(String(describing: result))")
                    return
                }

                DispatchQueue.main.async {
                    let homeVC = self.storyboard?.instantiateViewController(withIdentifier: "HomePageViewController") as! HomePageViewController
                    homeVC.emailText = email
                    let navVC = UINavigationController(rootViewController: homeVC)

                    if let window = UIApplication.shared.delegate?.window {
                        window?.rootViewController = navVC
                        window?.makeKeyAndVisible()
                    }
                }
            }
        }
    
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    func loginButton(_ loginButton: FBSDKLoginKit.FBLoginButton, didCompleteWith result: FBSDKLoginKit.LoginManagerLoginResult?, error: (any Error)?) {
        let token = result?.token?.tokenString
        let request = GraphRequest(graphPath: "me", parameters: ["fields": "email,name"], tokenString: token, version: nil, httpMethod: .get)
        
        
        request.start { connection, result, error in
            print("\(result ?? "")")
            
            guard let resultDict = result as? [String:Any] else{
                print("error")
                return
            }
            let homeVC = self.storyboard?.instantiateViewController(withIdentifier: "HomePageViewController") as! HomePageViewController
            homeVC.emailText = (resultDict["email"])! as! String
            self.navigationController?.pushViewController(homeVC, animated: true)
        }
    }
    func loginButtonDidLogOut(_ loginButton: FBSDKLoginKit.FBLoginButton) {
        print("Logout")
        
    }
}

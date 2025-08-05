//
//  LoginViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 02/08/25.
//

import UIKit
import FBSDKCoreKit
import FBSDKLoginKit
import GoogleSignIn

class LoginViewController: UIViewController, LoginButtonDelegate {
    
    @IBOutlet weak var btnFacebook: FBLoginButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        btnFacebook.titleLabel?.textAlignment = .center
        btnFacebook.permissions = ["public_profile", "email"]
        btnFacebook.delegate = self
        
        if UserManager.shared.isLoggedIn {
            fetchUserDataAndNavigate()
        }
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnGoogleLogin(_ sender: UIButton) {
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { [weak self] result, error in
            if let error {
                print("Error", error)
                return
            }
            guard let profile = result!.user.profile else {
                print("Invalid user profile")
                return
            }
            let name = profile.name
            let email = profile.email
                    
            UserManager.shared.currentUserName = name
            
            let homeVC = self?.storyboard?.instantiateViewController(identifier: "GoogleHomeViewController") as! GoogleHomeViewController
            homeVC.name = name
            self?.navigationController?.pushViewController(homeVC, animated: true)
            
            
            if GIDSignIn.sharedInstance.hasPreviousSignIn(){
                print("already login")
            }
        }
    }
    
    func loginButton(_ loginButton: FBSDKLoginKit.FBLoginButton, didCompleteWith result: FBSDKLoginKit.LoginManagerLoginResult?, error: (any Error)?) {
        guard error == nil else {
            print("Login error: \(error!.localizedDescription)")
            return
        }
        
        fetchUserDataAndNavigate()
    }
    
    func loginButtonDidLogOut(_ loginButton: FBSDKLoginKit.FBLoginButton) {
        print("Logged out from Facebook button")
        UserManager.shared.logout()
    }
    
    func fetchUserDataAndNavigate() {
        guard let token = AccessToken.current else { return }
        
        DispatchQueue.global(qos: .userInitiated).async {
            let request = GraphRequest(graphPath: "me", parameters: ["fields": "email,name"], tokenString: token.tokenString, version: nil, httpMethod: .get)
            
            request.start { [weak self] connection, result, error in
                guard let self = self else { return }
                
                guard let resultDict = result as? [String: Any],
                      let email = resultDict["email"] as? String else {
                    print("Error getting user data: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                UserManager.shared.currentUserEmail = email
                
                DispatchQueue.main.async {
                    let homeVC = self.storyboard?.instantiateViewController(withIdentifier: "HomePageViewController") as! HomePageViewController
                    self.navigationController?.pushViewController(homeVC, animated: true)
                }
            }
        }
    }
}

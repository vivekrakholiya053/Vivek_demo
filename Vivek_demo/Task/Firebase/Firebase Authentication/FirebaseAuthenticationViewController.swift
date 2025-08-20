//
//  FirebaseViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 14/08/25.
//

import UIKit
import FirebaseAuth

class FirebaseAuthenticationViewController: UIViewController {
    
    
    @IBOutlet weak var txtPassword: UITextField!
    @IBOutlet weak var txtEmail: UITextField!
    
    var manager = FirebaseManager.manager
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSignIn(_ sender: UIButton) {
        guard let email = txtEmail.text, !email.isEmpty,
              let password = txtPassword.text, !password.isEmpty else {
            print("All fields are required..!")
            return
        }
        
        manager.signIn(email: email, password: password) { result in
            switch result {
            case .success(let user):
                if let user = user {
                    print("Signed in: \(user.email ?? "No Email")")
                } else {
                    print("No user found.")
                }
            case .failure(let error):
                print("Sign in failed: \(error.localizedDescription)")
            }
        }
    }
    
    @IBAction func btnSignUp(_ sender: UIButton) {
        guard let email = txtEmail.text, !email.isEmpty,
              let password = txtPassword.text, !password.isEmpty else {
            print("All fields are required..!")
            return
        }
        
        manager.signUp(email: email, password: password) { result in
            switch result {
            case .success(let user):
                if let user = user {
                    print("Signed Up: \(user.email ?? "No Email")")
                } else {
                    print("Invalid data.")
                }
            case .failure(let error):
                print("Sign Up failed: \(error.localizedDescription)")
            }
        }
    }
    
    
    @IBAction func btnresetPassword(_ sender: UIButton) {
        guard let email = txtEmail.text, !email.isEmpty else{
            print("Please enter your email..!")
            return
        }
        
        manager.resetPassword(email: email) { result in
            switch result {
            case .success:
                print("Password reset email sent successfully!")
            case .failure:
                print("Email is not registered!")
            }
        }
    }
}

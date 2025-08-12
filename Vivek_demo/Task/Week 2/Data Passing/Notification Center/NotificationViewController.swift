//
//  NotificationViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit
import IQKeyboardManagerSwift

class NotificationViewController: UIViewController,UITextFieldDelegate {
    
    
    @IBOutlet weak var lblEmail: UITextField!
    @IBOutlet weak var lblName: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        lblName.delegate = self
        lblEmail.delegate = self
        
        lblEmail.keyboardType = .emailAddress

        NotificationCenter.default.addObserver(self, selector: #selector(passData(notification: )), name: .dict, object: nil)
        
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        IQKeyboardManager.shared.resignFirstResponder() // Keyboard hide kare
        IQKeyboardManager.shared.isEnabled = false
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
            IQKeyboardManager.shared.isEnabled = true       // Enable wapas
            return true
        }
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
  
    @IBAction func btnHome(_ sender: UIButton) {
        Alert()
        let home1Vc = self.storyboard?.instantiateViewController(withIdentifier: "Notification2ViewController") as! Notification2ViewController
        
        home1Vc.name = lblName.text ?? ""
        home1Vc.email = lblEmail.text ?? ""
        self.navigationController?.pushViewController(home1Vc, animated: true)
    }
    
    @objc func passData(notification:Notification)
    {
        if let userInfo = notification.userInfo!["userInfo"] as? [String:String]
        {
            if let name = userInfo["name"] {
                lblName.text = "\(name)"
            }
            if let email = userInfo["email"] {
                lblEmail.text = "\(email)"
            } 

        }
    }
    func Alert() -> Bool
    {
        
        if lblName.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Please enter your name")
            return true
        }
        if lblEmail.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Please enter your email")
            return true
        }
        if lblEmail.text?.isValidEmail == false{
            showAlert(title: "Alert!", message: "Please enter valid Email")
            return true
        }
        
        return false
    }
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if textField == lblName{
            let allowedCharacters = CharacterSet.letters
            return string.rangeOfCharacter(from: allowedCharacters.inverted) == nil
        }
        return true
    }
}

extension Notification.Name
{
    static let dict = Notification.Name("dictionary")
}

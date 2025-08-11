//
//  Notification2ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class Notification2ViewController: UIViewController,UITextFieldDelegate {

    
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtName: UITextField!
    
    var name : String = ""
    var email : String = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)
        txtName.delegate = self
        txtEmail.delegate = self
        
        txtName.text = name
        txtEmail.text = email
        
        txtEmail.keyboardType = .emailAddress
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnPassData(_ sender: UIButton) {
        if Alert(){
            return
        }
        let dict = ["userInfo" : ["name":txtName.text,"email":txtEmail.text]]
        
        NotificationCenter.default.post(name: .dict, object: nil, userInfo: dict)
        self.navigationController?.popViewController(animated: true)

    }
    func Alert() -> Bool
    {
        
        if txtName.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Please enter your name")
            return true
        }
        if txtEmail.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Please enter your email")
            return true
        }
        if txtEmail.text?.isValidEmail == false{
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
        
        if textField == txtName{
            let allowedCharacters = CharacterSet.letters
            return string.rangeOfCharacter(from: allowedCharacters.inverted) == nil
        }
        return true
    }
}

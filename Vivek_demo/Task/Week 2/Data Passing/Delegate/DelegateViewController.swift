//
//  DelegateViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit
import IQKeyboardManagerSwift

class DelegateViewController: UIViewController, dataPass,UITextFieldDelegate {
    
    
    @IBOutlet weak var lblCity: UITextField!
    @IBOutlet weak var lblContactNo: UITextField!
    @IBOutlet weak var lblName: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)
        lblContactNo.keyboardType = .numberPad
        lblContactNo.delegate = self
        lblCity.delegate = self
        lblContactNo.delegate = self
        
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
        checkEmpty()
        let homeVC = self.storyboard?.instantiateViewController(withIdentifier: "Delegate2ViewController") as? Delegate2ViewController
        homeVC?.delegate = self
        
        homeVC?.name = self.lblName.text ?? ""
        homeVC?.contactNo = self.lblContactNo.text ?? ""
        homeVC?.city = self.lblCity.text ?? ""
        self.navigationController?.pushViewController(homeVC!, animated: true)
    }
    func dataPassing(name: String, contactNo: String, city: String) {
        lblName.text = "\(name)"
        lblContactNo.text = "\(contactNo)"
        lblCity.text = "\(city)"
    }
    func checkEmpty() -> Bool {
        if lblName.text?.isEmpty == true {
            showAlert(message: "Please enter your name..!")
            return false
        } else if lblContactNo.text?.isEmpty == true {
            showAlert(message: "Please enter your Contact no..!")
            return false
        }else if lblContactNo.text!.count < 10 {
            showAlert(message: "Please enter 10 digit contact number..!")
            return false
        } else if lblCity.text?.isEmpty == true {
            showAlert(message: "Please enter your city..!")
            return false
        }
        return true
    }

    func showAlert(message: String) {
        let alert = UIAlertController(title: "Alert", message: message, preferredStyle: .alert)
        let doneButton = UIAlertAction(title: "Okay", style: .default)
        alert.addAction(doneButton)
        self.present(alert, animated: true)
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == lblContactNo{
            let currenText = textField.text ?? ""
            guard let stringRange = Range(range,in: currenText)
            else { return false }
            
            let UpdateText = currenText.replacingCharacters(in: stringRange, with: string)
            
            return UpdateText.count <= 10
        }
        
        if textField == lblCity || textField == lblName{
            let allowedCharacters = CharacterSet.letters
            return string.rangeOfCharacter(from: allowedCharacters.inverted) == nil
        }
        return true
    }
    
}

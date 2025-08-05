//
//  Closure2ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class Closure2ViewController: UIViewController ,UITextFieldDelegate{
    typealias completionHandler = ([String:Any]) -> Void
    
    @IBOutlet weak var txtCity: UITextField!
    @IBOutlet weak var txtContactNo: UITextField!
    @IBOutlet weak var txtName: UITextField!
    var completion : completionHandler?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        txtContactNo.keyboardType = .numberPad
        txtContactNo.delegate = self
        txtCity.delegate = self
        txtName.delegate = self
        
        navigationController?.setNavigationBarHidden(true, animated: true)
        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSave(_ sender: UIButton) {
        checkEmpty()
        guard let name = txtName.text else {return }
        guard let cno = txtContactNo.text else {return }
        guard let city = txtCity.text else {return }
        
        
        let dict = ["name":name, "Contactno":cno, "city":city]
        guard let completionBlock = completion else{ return }
        
        completionBlock(dict)

        self.navigationController?.popViewController(animated: true)
    }
    
    func checkEmpty() -> Bool {
        if txtName.text?.isEmpty == true {
            showAlert(message: "Name field is empty..!")
            return false
        } else if txtContactNo.text?.isEmpty == true {
            showAlert(message: "Contact No field is empty..!")
            return false
        }else if txtContactNo.text!.count < 10 {
            showAlert(message: "Please Enter 10 digit number..!")
            return false
        } else if txtCity.text?.isEmpty == true {
            showAlert(message: "City field is empty..!")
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
        if textField == txtContactNo{
            let currenText = textField.text ?? ""
            guard let stringRange = Range(range,in: currenText)
            else { return false }
            
            let UpdateText = currenText.replacingCharacters(in: stringRange, with: string)
            
            return UpdateText.count <= 10
        }
        
        if textField == txtName || textField == txtCity{
            let allowedCharacters = CharacterSet.letters
            return string.rangeOfCharacter(from: allowedCharacters.inverted) == nil
        }
        return true
    }
}
    

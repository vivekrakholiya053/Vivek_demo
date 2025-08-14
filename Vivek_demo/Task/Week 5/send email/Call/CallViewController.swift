//
//  CallViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 27/07/25.
//

import UIKit

class CallViewController: UIViewController,UITextFieldDelegate {

    @IBOutlet weak var txtContactNo: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()

        txtContactNo.delegate = self
        txtContactNo.keyboardType = .numberPad
    }
    

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    

    @IBAction func btnCall(_ sender: UIButton) {
        
        if validation(){
            return
        }
        
        let number = txtContactNo.text
        if let url = URL(string: "tel://" + number!)
        {
            if UIApplication.shared.canOpenURL(url)
            {
                UIApplication.shared.open(url,options: [:],completionHandler: nil)
            }
        }
            
    }
    func validation() -> Bool
    {
        if txtContactNo.text?.isEmpty == true{
            showAlert(title: "Alert!", message: "Contct no is Empty!")
            return true
        }
        if txtContactNo.text!.count < 10 {
            showAlert(title: "Alert!", message: "Please Enter 10 digit number..!")
            return true
        }
        if txtContactNo.text?.isValidPhone == false{
            showAlert(title: "Alert!", message: "Please Enter valid Contact no")
            return true
        }
        
        return false
    }
    
    func showAlert(title:String,message:String)
    {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let action = UIAlertAction(title: "Okay", style: .default)
        alert.addAction(action)
        self.present(alert,animated: true)
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currenText = textField.text ?? ""
        guard let stringRange = Range(range,in: currenText)
        else { return false }
        
        let UpdateText = currenText.replacingCharacters(in: stringRange, with: string)
        
        return UpdateText.count <= 10
    }
}

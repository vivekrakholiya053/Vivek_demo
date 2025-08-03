//
//  SMSViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 27/07/25.
//

import UIKit
import MessageUI

class SMSViewController: UIViewController,MFMessageComposeViewControllerDelegate,UITextFieldDelegate{
    
    @IBOutlet weak var txtTo: UITextField!
    @IBOutlet weak var txtSmsBody: UITextView!
    override func viewDidLoad() {
        super.viewDidLoad()

        txtTo.delegate = self
        txtTo.keyboardType = .numberPad
        txtSmsBody.layer.borderWidth = 1
        txtSmsBody.layer.borderColor = UIColor.systemGray4.cgColor
        txtSmsBody.layer.cornerRadius = 5
        
    }
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSms(_ sender: UIButton) {
        if validation(){
            return
        }
        
        let body = txtSmsBody.text
        let ToContact = txtTo.text
        
        
        if MFMessageComposeViewController.canSendText()
        {
            let msg = MFMessageComposeViewController()
            msg.recipients = [ToContact ?? ""]
            msg.body = body
            msg.messageComposeDelegate = self
            self.present(msg,animated: true)
        }
        
    }
    func validation() -> Bool
    {
        if txtTo.text?.isEmpty == true{
            showAlert(title: "Alert!", message: "Contact no field is Empty!")
            return true
        }
        if txtTo.text?.isValidPhone == false{
            showAlert(title: "Alert!", message: "Enter valid contact no")
            return true
        }
        if txtTo.text!.count < 10 {
            showAlert(title: "alert!", message: "Please Enter 10 digit number..!")
            return true
        }
        if txtSmsBody.text.isEmpty == true{
            showAlert(title: "Alert!", message: "Message body Empty")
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
    func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
        controller.dismiss(animated: true)
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currenText = textField.text ?? ""
        guard let stringRange = Range(range,in: currenText)
        else { return false }
        
        let UpdateText = currenText.replacingCharacters(in: stringRange, with: string)
        
        return UpdateText.count <= 10
    }
}

//
//  SMSViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 27/07/25.
//

import UIKit
import MessageUI

class SMSViewController: UIViewController,MFMessageComposeViewControllerDelegate{
    
    @IBOutlet weak var txtTo: UITextField!
    @IBOutlet weak var txtSmsBody: UITextView!
    override func viewDidLoad() {
        super.viewDidLoad()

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
        let Toemail = txtTo.text
        
        if MFMessageComposeViewController.canSendText()
        {
            let msg = MFMessageComposeViewController()
            if let Toemail = Toemail{
                msg.recipients = [Toemail]
            }
            msg.body = body
            self.present(msg,animated: true)
        }
        
    }
    func validation() -> Bool
    {
        if txtTo.text?.isEmpty == true{
            showAlert(title: "Alert!", message: "Email field is Empty!")
            return true
        }
        if txtTo.text?.isValidEmail == false{
            showAlert(title: "Alert!", message: "Please Enter valid Email")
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
}

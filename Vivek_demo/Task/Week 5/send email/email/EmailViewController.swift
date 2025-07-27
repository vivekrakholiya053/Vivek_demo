//
//  EmailViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 27/07/25.
//

import UIKit
import MessageUI

class EmailViewController: UIViewController,MFMailComposeViewControllerDelegate {

    @IBOutlet weak var txtBody: UITextView!
    @IBOutlet weak var txtSubject: UITextField!
    @IBOutlet weak var txtTo: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        txtBody.layer.borderWidth = 1
        txtBody.layer.borderColor = UIColor.systemGray4.cgColor
        txtBody.layer.cornerRadius = 5
        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSend(_ sender: UIButton) {
        if validation(){
            return
        }
        
        if MFMailComposeViewController.canSendMail(){
            let mail = MFMailComposeViewController()
            mail.mailComposeDelegate = self
            
            if let toEmail = txtTo.text{
                mail.setToRecipients([toEmail])
            }
            
            mail.setSubject(txtSubject.text!)
            mail.setMessageBody(txtBody.text, isHTML: true)
            
            self.present(mail,animated: true)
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
        if txtBody.text.isEmpty == true{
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
}

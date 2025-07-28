//
//  EmailViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 27/07/25.
//

import UIKit
import MessageUI

class EmailViewController: UIViewController,MFMailComposeViewControllerDelegate,UITextFieldDelegate {

    @IBOutlet weak var txtBody: UITextView!
    @IBOutlet weak var txtSubject: UITextField!
    @IBOutlet weak var txtTo: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        txtTo.delegate = self
        txtSubject.delegate = self
        
        txtBody.layer.borderWidth = 1
        txtBody.layer.borderColor = UIColor.systemGray4.cgColor
        txtBody.layer.cornerRadius = 5
        
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSend(_ sender: UIButton) {
        if validation(){
            return
        }
        let gmailURLString = "googlegmail:///co?to=\(txtTo.text ?? "")&subject=\(txtSubject.text ?? "")&body=\(txtBody.text ?? "")"
        if let gmailURL = URL(string: gmailURLString), UIApplication.shared.canOpenURL(gmailURL) {
                UIApplication.shared.open(gmailURL, options: [:], completionHandler: nil)
            } else {
                showAlert(title: "Gmail App Not Found", message: "Please install Gmail app to send email.")
            }
//        if MFMailComposeViewController.canSendMail(){
//            let mail = MFMailComposeViewController()
//            mail.mailComposeDelegate = self
//            
//            if let toEmail = txtTo.text{
//                mail.setToRecipients([toEmail])
//            }
//            
//            mail.setSubject(txtSubject.text!)
//            mail.setMessageBody(txtBody.text, isHTML: true)
//            
//            self.present(mail,animated: true)
//        }
//        else {
//            showAlert(title: "Mail not configured", message: "Please set up a mail account in the Mail app to send emails.")
//        }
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
    func mailComposeController(_ controller: MFMailComposeViewController,
                               didFinishWith result: MFMailComposeResult,
                               error: Error?) {
        controller.dismiss(animated: true, completion: nil)
    }

    
}

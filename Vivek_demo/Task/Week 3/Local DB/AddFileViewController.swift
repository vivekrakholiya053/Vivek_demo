//
//  AddFileViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 25/07/25.
//

import UIKit

class AddFileViewController: UIViewController,UITextFieldDelegate, UITextViewDelegate {

    @IBOutlet weak var txtFileContent: UITextView!
    @IBOutlet weak var tctFileName: UITextField!
    let maneger = DatabaseManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tctFileName.delegate = self
        txtFileContent.delegate = self

        txtFileContent.layer.borderWidth = 1
        txtFileContent.layer.borderColor = UIColor.systemGray4.cgColor
        txtFileContent.layer.cornerRadius = 5
        txtFileContent.font = UIFont.systemFont(ofSize: 14)
        txtFileContent.heightAnchor.constraint(equalToConstant: 150).isActive = true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnSave(_ sender: UIButton) {
        if Alert(){
            return
        }
        maneger.saveFile(name: tctFileName.text!, content: txtFileContent.text)
        self.navigationController?.popViewController(animated: true)
        
    }
    
    func Alert() -> Bool
    {
        var message = ""
        
        if tctFileName.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "FileName is empty")
            return true
        }
        if txtFileContent.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "File Content is empty")
            return true
        }
        
        return false
    }
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    
}

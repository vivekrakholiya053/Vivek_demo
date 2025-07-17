//
//  UpdateStudentDetailViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 16/07/25.
//

import UIKit

class UpdateStudentDetailViewController: UIViewController,UITextFieldDelegate {

    let maneger = DatabaseManager()
    
    @IBOutlet weak var txtName: UITextField!
    @IBOutlet weak var txtContactNo: UITextField!
    @IBOutlet weak var txtEmail: UITextField!
    
    var id = Student()
    var name:String = ""
    var email:String = ""
    var contactNo:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()

        txtName.text = name
        txtEmail.text = email
        txtContactNo.text = contactNo

        txtContactNo.delegate = self
        
        txtEmail.keyboardType = .emailAddress
        txtContactNo.keyboardType = .numberPad
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    @IBAction func btnUpdate(_ sender: UIButton) {
        checkEmpty()
            
        let updateDict = ["name":txtName.text,
                          "email":txtEmail.text,
                          "contactNo":txtContactNo.text]
        
        maneger.updateDetail(student: id, with: (updateDict as? [String:String])!)
        
        self.navigationController?.popViewController(animated: true)
    }
    
    func checkEmpty() -> Bool {
        if txtName.text?.isEmpty == true{
            showAlert(title: "Alert", message:  "Name field is empty")
        }
        else if txtEmail.text?.isEmpty == true{
            showAlert(title: "Alert", message:  "Email field is empty")
        }
        else if txtEmail.text?.isValidEmail == false{
            showAlert(title: "Alert", message:  "Please enter valid Email Address")
        }
        else if txtContactNo.text?.isEmpty == true{
            showAlert(title: "Alert", message:  "Contact no field is Empty")
        }
        else if txtContactNo.text?.isValidPhone == false{
            showAlert(title: "Alert", message:  "Please enter valid ContactNo")
        }
        return false
    }
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currenText = txtContactNo.text ?? ""
        guard let stringRange = Range(range,in: currenText)
        else { return false }
        
        let UpdateText = currenText.replacingCharacters(in: stringRange, with: string)
        
        return UpdateText.count <= 10
    }
}

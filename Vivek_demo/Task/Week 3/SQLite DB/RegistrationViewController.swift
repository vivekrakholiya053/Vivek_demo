//
//  RegistrationViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit
import IQKeyboardManagerSwift


class RegistrationViewController: UIViewController,UITextFieldDelegate, UIImagePickerControllerDelegate & UINavigationControllerDelegate {

    @IBOutlet weak var btnSave: UIButton!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtUname: UITextField!
    @IBOutlet weak var imgView: UIImageView!
    
    let helper = DatabaseHelper()
    

    override func viewDidLoad() {
        super.viewDidLoad()
        txtEmail.delegate = self
        txtUname.delegate = self
        txtEmail.keyboardType = UIKeyboardType.emailAddress
        
        let guester = UITapGestureRecognizer(target:self, action: #selector(openGallary(recognizer:)))
        imgView.addGestureRecognizer(guester)
        imgView.layer.cornerRadius = imgView.frame.size.width / 2
        imgView.clipsToBounds = true
        
        navigationController?.setNavigationBarHidden(true, animated: true)        
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
            IQKeyboardManager.shared.isEnabled = true       // Enable wapas
            return true
        }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    @IBAction func btnAdd(_ sender: UIButton) {
        if checkEmpty() {
            return
        }
        guard let name = txtUname.text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
        guard let email = txtEmail.text?.trimmingCharacters(in: .whitespacesAndNewlines)else{ return }
            
        helper.Insert(name: name, email: email, image: imgView.image)
        self.navigationController?.popViewController(animated: true)
    }

    @objc
    func openGallary(recognizer:UITapGestureRecognizer)
    {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        self.present(picker, animated: true)
        IQKeyboardManager.shared.resignFirstResponder() // Keyboard hide kare
        IQKeyboardManager.shared.isEnabled = false
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        let image = info[.originalImage] as? UIImage
        imgView.image = image
        picker.dismiss(animated: true)
    }
    
    func checkEmpty() -> Bool {
        if txtUname.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Name field is empty")
            return true
        }
        if txtEmail.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Email field is empty")
            return true
        }
        if txtEmail.text?.isValidEmail == false{
            showAlert(title: "Alert!", message: "Please Enter valid Email Address")
            return true
        }
        if imgView.image == UIImage(systemName: "person.circle") {
            showAlert(title: "Alert!", message: "Profile picture is not selected!")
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
    

extension String {

    var isValidEmail: Bool {
        return NSPredicate(format: "SELF MATCHES %@", "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,3}").evaluate(with: self)
    }
    var isValidPhone: Bool {
            let phoneRegex = "^[0-9+]{0,1}+[0-9]{5,16}$"
        let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex).evaluate(with: self)
        return phoneTest
    }

}

//
//  UpdateStudentTableViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 17/07/25.
//

import UIKit
import IQKeyboardManagerSwift

class UpdateStudentTableViewController: UIViewController,UIImagePickerControllerDelegate & UINavigationControllerDelegate,UITextFieldDelegate  {

    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtUname: UITextField!
    
    let helper = DatabaseHelper()
    var id : Int = 0
    var name:String = ""
    var email:String = ""
    var image:UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        txtUname.text = name
        txtEmail.text = email
        imgView.image = image ?? UIImage(systemName: "person.circle")
        txtEmail.delegate = self
        txtUname.delegate = self
        txtEmail.keyboardType = .emailAddress
        imgView.layer.cornerRadius = imgView.frame.size.width / 2
        imgView.clipsToBounds = true
        
        let guester = UITapGestureRecognizer(target:self, action: #selector(openGallary(recognizer:)))
        imgView.addGestureRecognizer(guester)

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
    
    
    
    @IBAction func btnUpdate(_ sender: UIButton) {
        if checkEmpty() {
            return
        }
        guard let name = txtUname.text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
        guard let email = txtEmail.text?.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
        
        helper.update(id: id, name: name, email: email, image: imgView.image)
        self.navigationController?.popViewController(animated: true)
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
        
        if imgView.image == UIImage(systemName: "person") {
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

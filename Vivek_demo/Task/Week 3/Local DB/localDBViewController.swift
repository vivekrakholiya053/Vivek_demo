//
//  localDBViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 16/07/25.
//

import UIKit

class localDBViewController: UIViewController,UITextFieldDelegate {


    @IBOutlet weak var tableView: UITableView!

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)


    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnAdd(_ sender: UIButton) {
        
        let alert = UIAlertController(title: "Add Student", message: "", preferredStyle: .alert)
        
        let contentView = UIViewController()
        contentView.preferredContentSize = CGSize(width: 250, height: 150)
        
                
        let labelname = UILabel()
        labelname.text = "File Name"
        labelname.font = UIFont.systemFont(ofSize: 14)
        labelname.textColor = .gray
        
        let nameField = UITextField()
        nameField.placeholder = "Enter File Name"
        nameField.borderStyle = .roundedRect
        nameField.keyboardType = .alphabet
       

        let fileContent = UILabel()
        fileContent.text = "File Content"
        fileContent.font = UIFont.systemFont(ofSize: 14)
        fileContent.textColor = .gray

        let emailField = UITextField()
        emailField.placeholder = "Enter File Content"
        emailField.borderStyle = .roundedRect
       
        

        let stackView = UIStackView(arrangedSubviews: [ labelname, nameField, fileContent, emailField])
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false

        contentView.view.addSubview(stackView)
        NSLayoutConstraint.activate([
                    stackView.centerXAnchor.constraint(equalTo: contentView.view.centerXAnchor),
                    stackView.centerYAnchor.constraint(equalTo: contentView.view.centerYAnchor),
                    stackView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.view.leadingAnchor, constant: 10),
                    stackView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.view.trailingAnchor, constant: -10)
                ])
        
        alert.setValue(contentView, forKey: "ContentViewController")
        
        let okButton = UIAlertAction(title: "Add", style: .default){ [self] _ in
            var message = ""
            if nameField.text?.isEmpty == true{
                message = "Please enter the name"
            }
            else if emailField.text?.isEmpty == true{
                message = "Please enter the email"
            }
            else if emailField.text?.isValidEmail == false{
                message = "Plese enter valid email"
            }

            if !message.isEmpty {
                let errorAlert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
                let addButton = UIAlertAction(title: "OK", style: .cancel)
                {
                    _ in
                    self.present(alert, animated: true)
                }
                errorAlert.addAction(addButton)
                self.present(errorAlert, animated: true)
                
            }
           
        }
        let cancelButton = UIAlertAction(title: "cancel", style: .cancel)
        alert.addAction(okButton)
        alert.addAction(cancelButton)
        self.present(alert,animated: true)
    }
    
}


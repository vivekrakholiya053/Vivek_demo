//
//  localDBViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 16/07/25.
//

import UIKit

class localDBViewController: UIViewController,UITextFieldDelegate {


    @IBOutlet weak var tableView: UITableView!
    var manager = DatabaseManager()
    var student = [Student]()
    override func viewDidLoad() {
        super.viewDidLoad()

        student = manager.getData()
        tableView.reloadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        student = manager.getData()
        tableView.reloadData()
    }
    
    @IBAction func btnAdd(_ sender: UIButton) {
        
        let alert = UIAlertController(title: "Add Student", message: "", preferredStyle: .alert)
        
        let contentView = UIViewController()
        contentView.preferredContentSize = CGSize(width: 250, height: 220)
        
                
        let labelname = UILabel()
        labelname.text = "Name"
        labelname.font = UIFont.systemFont(ofSize: 14)
        labelname.textColor = .gray
        
        let nameField = UITextField()
        nameField.placeholder = "Enter student name"
        nameField.borderStyle = .roundedRect
        nameField.keyboardType = .alphabet
       

        let labelemail = UILabel()
        labelemail.text = "Email"
        labelemail.font = UIFont.systemFont(ofSize: 14)
        labelemail.textColor = .gray

        let emailField = UITextField()
        emailField.placeholder = "Enter student email"
        emailField.borderStyle = .roundedRect
        emailField.keyboardType = .emailAddress
       
        
        let labelContact = UILabel()
        labelContact.text = "Contact No"
        labelContact.font = UIFont.systemFont(ofSize: 14)
        labelContact.textColor = .gray

        let contactField = UITextField()
        contactField.placeholder = "Enter student Contact No"
        contactField.borderStyle = .roundedRect
        contactField.keyboardType = .numberPad
        contactField.delegate = self
        

        let stackView = UIStackView(arrangedSubviews: [ labelname, nameField, labelemail, emailField, labelContact, contactField])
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
            else if contactField.text?.isEmpty == true{
                message = "Please enter the contact no"
            }
            else if contactField.text?.isValidPhone == false{
                message = "Please enter valid ContactNo"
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
                
            }else {
                
                let dict = ["name":nameField.text,"email":emailField.text,"contactNo":contactField.text]
                
                manager.insert(obeject: dict as! [String:String])
                student = manager.getData()
                tableView.reloadData()
            }
           
        }
        let cancelButton = UIAlertAction(title: "cancel", style: .cancel)
        alert.addAction(okButton)
        alert.addAction(cancelButton)
        self.present(alert,animated: true)
    }
    
}

extension localDBViewController:UITableViewDelegate,UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return student.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell") as! EmployeeTableViewCell
        
        cell.lblName.text = student[indexPath.row].name
        cell.lblEmail.text = student[indexPath.row].email
        cell.lblContactNo.text = (student[indexPath.row].contactNo)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete{
            let index = student[indexPath.row]
            manager.deleteData(id: indexPath.row)
            student.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
            
        }
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currenText = textField.text ?? ""
        guard let stringRange = Range(range,in: currenText)
        else { return false }
        
        let UpdateText = currenText.replacingCharacters(in: stringRange, with: string)
        
        return UpdateText.count <= 10
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let index = student[indexPath.row]

        let name = index.name
        let email = index.email
        let contactNo = index.contactNo
        
        
        let updateVC = self.storyboard?.instantiateViewController(withIdentifier: "UpdateStudentDetailViewController") as! UpdateStudentDetailViewController
        
        updateVC.id = index
        updateVC.name = name!
        updateVC.email = email!
        updateVC.contactNo = contactNo!
        
        self.navigationController?.pushViewController(updateVC, animated: true)
    }
}

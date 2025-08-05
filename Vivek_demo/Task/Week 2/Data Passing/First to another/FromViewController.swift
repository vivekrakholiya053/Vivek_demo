//
//  FromViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 07/07/25.
//

import UIKit

class Singleton{
    static var sharedInstance = Singleton()
    var name:String = ""
    var contactNo : String = ""
    var city : String = ""
}

class FromViewController: UIViewController ,UITextFieldDelegate{
   
    @IBOutlet weak var btnInstance: UIButton!
    @IBOutlet weak var btnSingleton: UIButton!
    @IBOutlet weak var btnSegue: UIButton!
    
    @IBOutlet weak var txtCity: UITextField!
    @IBOutlet weak var txtContactNo: UITextField!
    @IBOutlet weak var txtName: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        txtCity.delegate = self
        txtName.delegate = self
        txtContactNo.delegate = self
        

        txtContactNo.keyboardType = .numberPad
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    @IBAction func btnInstance(_ sender: UIButton) {
        checkEmpty()
        let storyboard = UIStoryboard(name: "ToViewController", bundle: nil)
        if let instanceVC = storyboard.instantiateViewController(withIdentifier: "ToViewController") as? ToViewController
        {
            instanceVC.Name = txtName.text ?? ""
            instanceVC.contactNo = txtContactNo.text ?? ""
            instanceVC.city = txtCity.text ?? ""
            self.navigationController?.pushViewController(instanceVC, animated: true)
        }

    }
    
    @IBAction func btnSegue(_ sender: UIButton) {
        checkEmpty()
        performSegue(withIdentifier: "segueVC", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        checkEmpty()

        if segue.identifier == "segueVC",
            let segueVc = segue.destination as? SegueViewController
        {
            segueVc.name = txtName.text!
            segueVc.contactNo = txtContactNo.text!
            segueVc.city = txtCity.text!
        }
    }
    
    
    @IBAction func btnSingleton(_ sender: UIButton) {
        checkEmpty()
        if let instanceVC = storyboard?.instantiateViewController(withIdentifier: "SingletonViewController") as? SingletonViewController {
            
            Singleton.sharedInstance.name = txtName.text!
            Singleton.sharedInstance.contactNo = txtContactNo.text!
            Singleton.sharedInstance.city = txtCity.text!
          
            self.navigationController?.pushViewController(instanceVC, animated: true)
        }
    }
    
    func checkEmpty() -> Bool {
        if txtName.text?.isEmpty == true {
            showAlert(message: "Name field is empty..!")
            return false
        } else if txtContactNo.text?.isEmpty == true {
            showAlert(message: "Contact No field is empty..!")
            return false
        }else if txtContactNo.text!.count < 10 {
            showAlert(message: "Please Enter 10 digit number..!")
            return false
        }
        else if txtCity.text?.isEmpty == true {
            showAlert(message: "City field is empty..!")
            return false
        }
        return true
    }

    func showAlert(message: String) {
        let alert = UIAlertController(title: "Alert", message: message, preferredStyle: .alert)
        let doneButton = UIAlertAction(title: "Okay", style: .default)
        alert.addAction(doneButton)
        self.present(alert, animated: true)
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == txtContactNo{
            let currenText = textField.text ?? ""
            guard let stringRange = Range(range,in: currenText)
            else { return false }
            
            let UpdateText = currenText.replacingCharacters(in: stringRange, with: string)
            
            return UpdateText.count <= 10
        }
        
        if textField == txtName || textField == txtCity{
            let allowedCharacters = CharacterSet.letters
            return string.rangeOfCharacter(from: allowedCharacters.inverted) == nil
        }
        return true
    }
}


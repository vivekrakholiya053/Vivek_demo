//
//  ViewController.swift
//  Passing_data
//
//  Created by Rakholiya vivek on 12/07/25.
//

import UIKit


class ViewController: UIViewController,UITextFieldDelegate {
    
    @IBOutlet weak var btnInstance: UIButton!
    @IBOutlet weak var btnSingleton: UIButton!
    @IBOutlet weak var btnSegue: UIButton!
    
    @IBOutlet weak var txtCity: UITextField!
    @IBOutlet weak var txtContactNo: UITextField!
    @IBOutlet weak var txtName: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        txtCity.delegate = self
        txtName.delegate = self
        txtContactNo.delegate = self
    }


    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    @IBAction func btnInstance(_ sender: UIButton) {
        checkEmpty()
        if let instanceVC = storyboard?.instantiateViewController(withIdentifier: "InstanceViewController") as? InstanceViewController {
            instanceVC.name = txtName.text ?? ""
            instanceVC.contactNo = txtContactNo.text ?? ""
            instanceVC.city = txtCity.text ?? ""
            self.navigationController?.pushViewController(instanceVC, animated: true)
        }

    }
    
    @IBAction func btnSegue(_ sender: UIButton) {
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
    
    func checkEmpty()
    {
        if txtCity.text?.isEmpty == true || txtName.text?.isEmpty == true || txtContactNo.text?.isEmpty == true{
            print("Taxt Field is Empty")
            
            let alert = UIAlertController(title: "Alert", message: "Text Fields are empty", preferredStyle: .alert)
            let doneButton = UIAlertAction(title: "Okay", style: .default)
            alert.addAction(doneButton)
            self.present(alert,animated: true)
        }

    }
    
}

class Singleton{
    static var sharedInstance = Singleton()
    var name:String = ""
    var contactNo : String = ""
    var city : String = ""
}

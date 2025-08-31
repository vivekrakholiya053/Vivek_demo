//
//  SaveDataViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 31/08/25.
//

import UIKit

class SaveDataViewController: UIViewController {

    @IBOutlet weak var tctContactNo: UITextField!
    @IBOutlet weak var txtName: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSave(_ sender: UIButton) {
        
        let name = txtName.text!
        let cno = tctContactNo.text!
        
        let user = userModel(name: name, cno: Int(cno)!)
        saveData(user: user)
        
        self.navigationController?.popViewController(animated: true)
        
    }
    
    func saveData(user:userModel)
    {
        var userArr = [userModel]()
        if let userData = UserDefaults.standard.value(forKey: "userDetails") as? Data
        {
            if let decoded = try? JSONDecoder().decode([userModel].self, from: userData) {
                userArr = decoded
            }
        }
        userArr.append(user)
        
        if let encoded = try? JSONEncoder().encode(userArr)
        {
            UserDefaults.standard.set(encoded, forKey: "userDetails")
            print("User saved in UserDefaults..!")
        }
    }
}

//
//  UpdateFileViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 20/07/25.
//

import UIKit

class UpdateFileViewController: UIViewController,UITextFieldDelegate {

    @IBOutlet weak var txtFileContent: UITextView!
    @IBOutlet weak var txtFileName: UITextField!
    
    var name : String = ""
    var content : String = ""
    
    let maneger = DatabaseManager()
    var index : Files?
    override func viewDidLoad() {
        super.viewDidLoad()
        
        txtFileName.text = name
        txtFileContent.text = content
        
        txtFileName.delegate = self
        txtFileContent.layer.borderWidth = 1
        txtFileContent.layer.borderColor = UIColor.systemGray4.cgColor
        txtFileContent.layer.cornerRadius = 5
        


    }
    

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnUpdate(_ sender: UIButton) {
        guard let nameText = txtFileName.text, !nameText.isEmpty,
            let contentText = txtFileContent.text, !contentText.isEmpty,
            let selectedIndex = index else {
                return
        }
        let dict = ["name":nameText,"content":contentText]
        
        maneger.updateFileDetail(index: selectedIndex, object: dict as! [String:String])
        
        self.navigationController?.popViewController(animated: true)
        
    }
}

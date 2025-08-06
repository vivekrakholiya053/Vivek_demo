//
//  TextFieldViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class TextFieldViewController: UIViewController ,UITextFieldDelegate{

    
    @IBOutlet weak var txt1: UITextField!
    @IBOutlet weak var txt2: UITextField!
    @IBOutlet weak var txt4: UITextField!
    @IBOutlet weak var txt3: UITextField!
    
    @IBOutlet weak var myTExtField: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
        myTExtField.delegate = self
        txt1.delegate = self
        txt2.delegate = self
        txt3.delegate = self
        txt4.delegate = self
        self.title = "Text Field"
        
        txt1.autocapitalizationType = .allCharacters
        txt2.autocapitalizationType = .none
        txt3.autocapitalizationType = .sentences
        txt4.autocapitalizationType = .words

        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)

    }
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }

    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == myTExtField{
            let currenText = textField.text ?? ""
            guard let stringRange = Range(range,in: currenText)
            else { return false }
            
            let UpdateText = currenText.replacingCharacters(in: stringRange, with: string)
            
            return UpdateText.count <= 10
        }
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        print("Started editing: \(textField.text ?? "")")
        textField.backgroundColor = .white
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        print("Ended editing: \(textField.text ?? "")")
        textField.backgroundColor = .opaqueSeparator
        
    }
    
//    func textField(_ textField: UITextField, editMenuForCharactersIn range: NSRange, suggestedActions: [UIMenuElement]) -> UIMenu? {
//
//        let cities = ["Surat", "Rajkot", "Delhi", "Mumbai","Surat", "Rajkot", "Delhi", "Mumbai","Surat", "Rajkot", "Delhi", "Mumbai"]
//        let ogCity = Array(NSOrderedSet(array:cities)) as! [String]
//
//        let actions = ogCity.map { city in
//            UIAction(title: city) { _ in
//                if let textRange = Range(range, in: textField.text ?? "") {
//                    let updatedText = (textField.text ?? "").replacingCharacters(in: textRange, with: city)
//                    textField.text = updatedText
//                }
//            }
//        }
//
//        return UIMenu(title: "Select City", children: actions)
//    }

    
        
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    

}

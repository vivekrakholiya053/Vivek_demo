//
//  FirestoreDatabaseViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 18/08/25.
//

import UIKit
import FirebaseFirestore

class FirestoreDatabaseViewController: UIViewController {

    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtName: UITextField!
    @IBOutlet weak var imgView: UIImageView!
    
    var db : Firestore!
    override func viewDidLoad() {
        super.viewDidLoad()

        db = Firestore.firestore()
        let gesture = UITapGestureRecognizer(target: self, action: #selector(openGallary(sender: )))
        imgView.addGestureRecognizer(gesture)
        imgView.isUserInteractionEnabled = true
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnSave(_ sender: UIButton) {
        guard let name = txtName.text, !name.isEmpty else {
            print("Please enter your name")
            return
        }
        guard let email = txtEmail.text, !email.isEmpty else {
            print("Please enter your email")
            return
        }
        guard let image = imgView.image else {
            print("Please select an image")
            return
        }
        if let imageData = image.jpegData(compressionQuality: 0.5) {
            let base64String = imageData.base64EncodedString()
            
            db.collection("Users").document("Admin").setData([
                "name":name,
                "email":email,
                "image":base64String
            ]){
                error in
                if error != nil{
                    print("Error")
                }
                else{
                    print("Data inserted...!")
                }
            }
        }
    }
    
}
extension FirestoreDatabaseViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    @objc func openGallary(sender: UITapGestureRecognizer) {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .savedPhotosAlbum
        self.present(picker, animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        let image = info[.originalImage] as? UIImage
        imgView.image = image
        picker.dismiss(animated: true)
    }
}

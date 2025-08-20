//
//  UpdateViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 17/08/25.
//

import UIKit
import FirebaseDatabase
 
class UpdateViewController: UIViewController {
    
    @IBOutlet weak var txtName: UITextField!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var imgView: UIImageView!
    
    var key: String = ""
    var name : String = ""
    var email : String = ""
    var image : String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        txtName.text = name
        txtEmail.text = email
        if let imageData = Data(base64Encoded: image),
           let decodedImage = UIImage(data: imageData) {
            imgView.image = decodedImage
        } else {
            imgView.image = UIImage(systemName: "person.circle")
        }
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(openGallary(sender: )))
        imgView.addGestureRecognizer(gesture)
        imgView.isUserInteractionEnabled = true
    }
    
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func convertImageToBase64(image: UIImage) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.7) else { return nil }
        return imageData.base64EncodedString()
    }

    @IBAction func btnUpdate(_ sender: UIButton) {
        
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
        guard let base64Image = convertImageToBase64(image: image) else {
            print("Image conversion failed")
            return
        }
        let dict: [String: Any] = [
            "name": name,
            "email": email,
            "profileImage": base64Image
        ]
        
        let ref = Database.database().reference()        
        ref.child("chat").child(key).updateChildValues(dict) { error, _ in
            if let error = error {
                print("Update failed: \(error.localizedDescription)")
            } else {
                print("✅ Data updated successfully")
                self.navigationController?.popViewController(animated: true)
            }
        }
        
    }
    
}

extension UpdateViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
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

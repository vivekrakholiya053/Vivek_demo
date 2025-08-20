//
//  RealtimeDatabaseViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 17/08/25.
//

import UIKit
import FirebaseDatabase

class RealtimeDatabaseViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtName: UITextField!
    var chat = [chatModel]()
    var ref = DatabaseReference.init()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        ref = Database.database().reference()
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(openGallary(sender: )))
        imgView.addGestureRecognizer(gesture)
        imgView.isUserInteractionEnabled = true
        getData()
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
            
            let dict: [String: Any] = [
                "name": name,
                "email": email,
                "profileImage": base64String
            ]
            self.ref.child("chat").childByAutoId().setValue(dict) { error, _ in
                if let error = error {
                    print("Error saving data: \(error.localizedDescription)")
                } else {
                    print("Data saved successfully with Base64 image")
                    self.getData()
                }
            }
        }
    }
    
    func getData() {
        self.ref.child("chat").observe(.value) { snapshot in
            self.chat.removeAll()
            if let snapShot = snapshot.children.allObjects as? [DataSnapshot] {
                for snap in snapShot {
                    if let mainDict = snap.value as? [String: AnyObject] {
                        let name = mainDict["name"] as? String ?? ""
                        let email = mainDict["email"] as? String ?? ""
                        let profileImage = mainDict["profileImage"] as? String ?? ""
                        
                        let model = chatModel(
                            key: snap.key,   
                            name: name,
                            email: email,
                            profileImage: profileImage
                        )
                        self.chat.append(model)
                    }
                }
                self.tableView.reloadData()
            }
        }
    }

    func deleteData(key:String)
    {
        ref.child("chat").child(key).setValue(nil)
    }
}

extension RealtimeDatabaseViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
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

extension RealtimeDatabaseViewController:UITableViewDelegate,UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return chat.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell",for: indexPath) as! RealtimeDatabaseTableViewCell
        cell.chatModel = chat[indexPath.row]

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let index = chat[indexPath.row]
        
        if let updateVC = self.storyboard?.instantiateViewController(identifier: "UpdateViewController") as? UpdateViewController
        {
            updateVC.name = index.name
            updateVC.email = index.email
            updateVC.image = index.profileImage
            updateVC.key = index.key
            self.navigationController?.pushViewController(updateVC, animated: true)
        }
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        let index = chat[indexPath.row]
        if editingStyle == .delete
        {
            deleteData(key: index.key)
            chat.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
        }
        tableView.reloadData()
    }
}

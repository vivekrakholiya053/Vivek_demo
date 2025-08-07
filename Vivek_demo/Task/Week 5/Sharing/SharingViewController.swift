//
//  SharingViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 05/08/25.
//

import UIKit
import FBSDKShareKit

class SharingViewController: UIViewController,UIDocumentInteractionControllerDelegate{

    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var txtContent: UITextField!
    var documentInteractionController: UIDocumentInteractionController!

    override func viewDidLoad() {
        super.viewDidLoad()

        let tap = UITapGestureRecognizer(target: self, action: #selector(openGallary))
        imgView.addGestureRecognizer(tap)
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnFaceBook(_ sender: UIButton) {
        guard let imageToShare = imgView.image,
              let textToShare = txtContent.text,
              !textToShare.isEmpty else {
            print("Image or text is missing.")
            return
        }

        let content = SharePhotoContent()
        
        let photo = SharePhoto(image: imageToShare, isUserGenerated: true)
        content.photos = [photo]
        photo.caption = textToShare
        let dialog = ShareDialog(viewController: self, content: content, delegate: nil)
        dialog.mode = .automatic
        
        dialog.show()
    }
    
    @IBAction func btnInstagram(_ sender: UIButton) {
        guard let imageInstagram = imgView.image else {
            print("No image selected")
            return
        }

        guard let imageData = imageInstagram.jpegData(compressionQuality: 1.0) else {
            print("Image conversion failed")
            return
        }

        let tempPath = (NSTemporaryDirectory() as NSString).appendingPathComponent("instagram.jpg")
        let fileURL = URL(fileURLWithPath: tempPath)

        do {
            try imageData.write(to: fileURL)
        } catch {
            print("Error writing image: \(error)")
            return
        }

        let instagramURL = URL(string: "instagram://app")!
        if UIApplication.shared.canOpenURL(instagramURL) {
            documentInteractionController = UIDocumentInteractionController(url: fileURL)
            documentInteractionController.uti = "com.instagram.exclusivegram"
            documentInteractionController.delegate = self

            documentInteractionController.annotation = ["InstagramCaption": txtContent.text ?? ""]

            documentInteractionController.presentOpenInMenu(from: self.view.bounds, in: self.view, animated: true)
        } else {
            showAlert(message: "Instagram is not installed..!")
        }
    }


    @IBAction func btnWhatsapp(_ sender: UIButton) {
        guard let image = imgView.image else {
            print("No image found")
            return
        }

        guard let imageData = image.jpegData(compressionQuality: 1.0) else {
            print("Image conversion failed")
            return
        }

        let tempPath = (NSTemporaryDirectory() as NSString).appendingPathComponent("whatsapp.jpg")
        let fileURL = URL(fileURLWithPath: tempPath)

        do {
            try imageData.write(to: fileURL)
        } catch {
            print("Error writing image: \(error)")
            return
        }

        if UIApplication.shared.canOpenURL(URL(string: "whatsapp://app")!) {
            documentInteractionController = UIDocumentInteractionController(url: fileURL)
            documentInteractionController.uti = "net.whatsapp.image"
            documentInteractionController.delegate = self

            documentInteractionController.presentOpenInMenu(from: self.view.bounds, in: self.view, animated: true)
        } else {
            showAlert(message: "Whatsapp is not installed..!")
        }
    }
    
    func showAlert(message:String)
    {
        let alert = UIAlertController(title: "Alert!", message: message, preferredStyle: .alert)
        let okay = UIAlertAction(title: "okay", style: .default)
        alert.addAction(okay)
        self.present(alert,animated: true)
    }

}

extension SharingViewController:UIImagePickerControllerDelegate & UINavigationControllerDelegate
{
    
    @objc func openGallary(sender:UITapGestureRecognizer)
    {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        self.present(picker,animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        let image = info[.originalImage] as? UIImage
        imgView.image = image
        picker.dismiss(animated: true)
    }
}

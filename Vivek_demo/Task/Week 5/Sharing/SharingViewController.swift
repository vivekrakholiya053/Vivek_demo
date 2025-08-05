//
//  SharingViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 05/08/25.
//

import UIKit
import FBSDKShareKit

class SharingViewController: UIViewController  {

    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var txtContent: UITextField!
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

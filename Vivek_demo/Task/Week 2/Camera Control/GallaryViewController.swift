//
//  GallaryViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 08/07/25.
//

import UIKit

protocol GallaryViewControllerDelegate: AnyObject {
    func didSaveImage(_ image: UIImage)
    var imgArr: [UIImage] { get set }
}


class GallaryViewController: UIViewController {

    weak var delegate: GallaryViewControllerDelegate?

    @IBOutlet weak var imageView: UIImageView!
    var capturImage : UIImage?
    override func viewDidLoad() {
        super.viewDidLoad()

        imageView.image = capturImage
    }
    
    @IBAction func btnCancel(_ sender: UIButton) {
        self.dismiss(animated: true)
        if let storyboard = storyboard?.instantiateViewController(withIdentifier: "CameraViewController") as? CameraViewController
        {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    @IBAction func btnSave(_ sender: UIButton) {
        
        guard let image = imageView.image else { return }
           
           if let imageData = image.pngData(), let compressedImage = UIImage(data: imageData) {
               UIImageWriteToSavedPhotosAlbum(compressedImage, nil, nil, nil)
           }
        self.delegate?.didSaveImage(image)
        self.navigationController?.popViewController(animated: true)

//           let alert = UIAlertController(title: "Image Saved!", message: "Your image has been saved", preferredStyle: .alert)
//           let doneButton = UIAlertAction(title: "Done", style: .default) { _ in
//               self.delegate?.didSaveImage(image)
//               self.navigationController?.popViewController(animated: true)
//           }
//           alert.addAction(doneButton)
//           self.present(alert, animated: true)
    }
}

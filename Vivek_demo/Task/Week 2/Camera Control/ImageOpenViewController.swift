//
//  ImageOpenViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 18/07/25.
//

import UIKit

class ImageOpenViewController: UIViewController {

    @IBOutlet weak var imageView: UIImageView!
    
    var selectedImage : UIImage?
    override func viewDidLoad() {
        super.viewDidLoad()
        
        imageView.image = selectedImage

    }
    

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

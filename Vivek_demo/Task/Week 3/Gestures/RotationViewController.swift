//
//  RotationViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 17/07/25.
//

import UIKit

class RotationViewController: UIViewController {

    @IBOutlet weak var imageVIew: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        let rotate = UIRotationGestureRecognizer(target: self, action: #selector(rotateGesture(sender: )))
        imageVIew.addGestureRecognizer(rotate)
    }
    
    @objc func rotateGesture(sender:UIRotationGestureRecognizer)
    {
        sender.view?.transform = (sender.view?.transform.rotated(by: sender.rotation))!
        sender.rotation = 0
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

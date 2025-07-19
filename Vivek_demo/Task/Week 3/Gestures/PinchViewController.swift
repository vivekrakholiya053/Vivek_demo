//
//  PinchViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 17/07/25.
//

import UIKit

class PinchViewController: UIViewController {

    @IBOutlet weak var imageView: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(pinchGesture(sender: )))
        imageView.addGestureRecognizer(pinch)
    }
    
    @objc func pinchGesture(sender:UIPinchGestureRecognizer)
    {
        print("zoom in")
        sender.view?.transform = (sender.view?.transform.scaledBy(x: sender.scale, y: sender.scale))!
        sender.scale = 1.0
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

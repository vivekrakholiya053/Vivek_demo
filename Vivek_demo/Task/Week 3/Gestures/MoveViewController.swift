//
//  MoveViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 17/07/25.
//

import UIKit

class MoveViewController: UIViewController {

    @IBOutlet weak var imageView: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        let move  = UIPanGestureRecognizer(target: self, action: #selector(moveGesture(sender: )))
        imageView.addGestureRecognizer(move)
    }
    

    @objc func moveGesture(sender:UIPanGestureRecognizer)
    {
        let translation = sender.translation(in: imageView)
        sender.view?.center = CGPoint(x: ((sender.view?.center.x)!) + translation.x, y: ((sender.view?.center.y)!) + translation.y)
        
        sender.setTranslation(CGPoint.zero, in: imageView)
    }
    
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

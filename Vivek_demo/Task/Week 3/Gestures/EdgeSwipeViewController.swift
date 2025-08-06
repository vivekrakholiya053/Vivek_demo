//
//  EdgeSwipeViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 21/07/25.
//

import UIKit

class EdgeSwipeViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let LeftedgePan = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(handleEdgePan(sender:)))
        LeftedgePan.edges = [.left]
        self.view.addGestureRecognizer(LeftedgePan)
        
        let RightedgePan = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(handleEdgePan(sender:)))
        RightedgePan.edges = [.right]
        self.view.addGestureRecognizer(RightedgePan)
    }
    
    @objc func handleEdgePan(sender:UIScreenEdgePanGestureRecognizer)
    {
            switch sender.edges{
            case .left:
                self.navigationController?.popViewController(animated: true)
            case .right:
                self.navigationController?.popViewController(animated: true)
            default:
                print("Default")
            }
    }
  

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

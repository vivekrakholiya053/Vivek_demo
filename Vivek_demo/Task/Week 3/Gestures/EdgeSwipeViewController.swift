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
                GlobalData.toastView(messsage: "Edge swipe from Left side", view: self.view)
            case .right:
                GlobalData.toastView(messsage: "Edge swipe from Right side", view: self.view)
            default:
                print("Default")
            }
    }
  

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

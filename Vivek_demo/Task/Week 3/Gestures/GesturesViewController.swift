//
//  GesturesViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 17/07/25.
//

import UIKit

class GesturesViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSwipe(_ sender: UIButton) {
        if let topVC = self.storyboard?.instantiateViewController(withIdentifier: "SwipeTopViewController") as? SwipeTopViewController
        {
            self.navigationController?.pushViewController(topVC, animated: true)
        }
    }
    
    @IBAction func btnPinch(_ sender: UIButton) {
        if let pinchVC = self.storyboard?.instantiateViewController(withIdentifier: "PinchViewController") as? PinchViewController
        {
            self.navigationController?.pushViewController(pinchVC, animated: true)
        }
    }
    
    
    @IBAction func btnRotate(_ sender: UIButton) {
        if let rotateVC = self.storyboard?.instantiateViewController(withIdentifier: "RotationViewController") as? RotationViewController
        {
            self.navigationController?.pushViewController(rotateVC, animated: true)
        }
    }
    
    @IBAction func btnMove(_ sender: UIButton) {
        if let moveVC = self.storyboard?.instantiateViewController(withIdentifier: "MoveViewController") as? MoveViewController
        {
            self.navigationController?.pushViewController(moveVC, animated: true)
        }
    }
    
    @IBAction func btnTap(_ sender: UIButton) {
        if let moveVC = self.storyboard?.instantiateViewController(withIdentifier: "TapViewController") as? TapViewController
        {
            self.navigationController?.pushViewController(moveVC, animated: true)
        }
    }
    
    
    @IBAction func btnEdge(_ sender: UIButton) {
        if let edgeVC = self.storyboard?.instantiateViewController(withIdentifier: "EdgeSwipeViewController") as? EdgeSwipeViewController
        {
            self.navigationController?.pushViewController(edgeVC, animated: true)
        }
    }
}

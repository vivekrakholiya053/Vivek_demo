//
//  SwipeTopViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 17/07/25.
//

import UIKit

class SwipeTopViewController: UIViewController {

    @IBOutlet weak var imgView: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        
        let swipeTop = UISwipeGestureRecognizer(target: self, action: #selector(swipeTop(sender:)))
        swipeTop.direction = .up
        swipeTop.numberOfTouchesRequired = 1
        imgView.addGestureRecognizer(swipeTop)
        
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(swiprRight(sender:)))
        swipeRight.direction = .right
        swipeRight.numberOfTouchesRequired = 1
        imgView.addGestureRecognizer(swipeRight)

        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(swipeLeft(sender:)))
        swipeLeft.direction = .left
        swipeLeft.numberOfTouchesRequired = 1
        imgView.addGestureRecognizer(swipeLeft)

        let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(swipeDown(sender:)))
        swipeDown.direction = .down
        swipeDown.numberOfTouchesRequired = 1
        imgView.addGestureRecognizer(swipeDown)
    }

    @objc func swipeTop(sender : UISwipeGestureRecognizer)
    {
        print("Top Swipe")
        GlobalData.toastView(messsage: "Top Swipe", view: self.view)
    }
    @objc func swiprRight(sender : UISwipeGestureRecognizer)
    {
        print("Right Swipe")
        GlobalData.toastView(messsage: "Right Swipe", view: self.view)
    }
    @objc func swipeLeft(sender : UISwipeGestureRecognizer)
    {
        print("Left Swipe")
        GlobalData.toastView(messsage: "Left Swipe", view: self.view)
    }
    @objc func swipeDown(sender : UISwipeGestureRecognizer)
    {
        print("Bottom Swipe")
        GlobalData.toastView(messsage: "Bottom Swipe", view: self.view)
    }
    
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}
public class GlobalData{
    class func toastView(messsage : String, view: UIView ){
            let toastLabel = UILabel(frame: CGRect(x: view.frame.size.width/2 - 150, y: view.frame.size.height-100, width: 300,  height : 35))
            toastLabel.backgroundColor =  UIColor.black.withAlphaComponent(0.6)
            toastLabel.textColor = UIColor.white
            toastLabel.textAlignment = NSTextAlignment.center;
            view.addSubview(toastLabel)
            toastLabel.text = messsage
            toastLabel.alpha = 1.0
            toastLabel.layer.cornerRadius = 10;
            toastLabel.clipsToBounds  =  true
            UIView.animate(withDuration: 3.0, delay: 0.1, options: UIView.AnimationOptions.curveEaseOut, animations: {
                toastLabel.alpha = 0.0
                
            })
        }
}

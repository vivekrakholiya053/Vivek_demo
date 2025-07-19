//
//  TapViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 17/07/25.
//

import UIKit

class TapViewController: UIViewController {


    @IBOutlet weak var imageVIew: UIImageView!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        
        let oneTap = UITapGestureRecognizer(target: self, action: #selector(oneTap(sender:)))
        oneTap.numberOfTapsRequired = 1
        oneTap.numberOfTouchesRequired = 1
        imageVIew.addGestureRecognizer(oneTap)
        
        let twoTap = UITapGestureRecognizer(target: self, action: #selector(twoTap(sender:)))
        twoTap.numberOfTapsRequired = 2
        twoTap.numberOfTouchesRequired = 1
        imageVIew.addGestureRecognizer(twoTap)
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(longPress(sender:)))
        longPress.minimumPressDuration = 0.5
        imageVIew.addGestureRecognizer(longPress)
        
    }
    @objc func oneTap(sender:UITapGestureRecognizer)
    {
        GlobalData.toastView(messsage: "One Tap", view: self.view)
    }
    @objc func twoTap(sender:UITapGestureRecognizer)
    {
        GlobalData.toastView(messsage: "Two Tap", view: self.view)
    }
    
    @objc func longPress(sender:UILongPressGestureRecognizer)
    {
        GlobalData.toastView(messsage: "Long Pressed", view: self.view)
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    

}

//
//  NotificationViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class NotificationViewController: UIViewController {
    
    
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var lblName: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        
        NotificationCenter.default.addObserver(self, selector: #selector(passData(notification: )), name: .dict, object: nil)
        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
  
    @IBAction func btnHome(_ sender: UIButton) {
        let home1Vc = self.storyboard?.instantiateViewController(withIdentifier: "Notification2ViewController") as! Notification2ViewController
        
        self.navigationController?.pushViewController(home1Vc, animated: true)
    }
    
    @objc func passData(notification:Notification)
    {
        if let userInfo = notification.userInfo!["userInfo"] as? [String:String]
        {
            if let name = userInfo["name"] as? String {
                lblName.text = "Name :- \(name)"
            }
            if let email = userInfo["email"] as? String {
                lblEmail.text = "Email :- \(email)"
            } 

        }
    }
}

extension Notification.Name
{

    static let dict = Notification.Name("dictionary")
}

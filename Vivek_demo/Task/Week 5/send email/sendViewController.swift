//
//  sendViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 27/07/25.
//

import UIKit

class sendViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnEmail(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "EmailViewController", bundle: nil)
        if let emailVC = storyboard.instantiateViewController(withIdentifier: "EmailViewController") as? EmailViewController
        {
            self.navigationController?.pushViewController(emailVC, animated: true)
        }
    }
    
    @IBAction func btnSMS(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "SMSViewController", bundle: nil)
        if let smsVC = storyboard.instantiateViewController(withIdentifier: "SMSViewController") as? SMSViewController
        {
            self.navigationController?.pushViewController(smsVC, animated: true)
        }
    }
    
    @IBAction func btnCall(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "CallViewController", bundle: nil)
        if let smsVC = storyboard.instantiateViewController(withIdentifier: "CallViewController") as? CallViewController
        {
            self.navigationController?.pushViewController(smsVC, animated: true)
        }
    }
}

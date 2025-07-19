//
//  DataPassViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class DataPassViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

        // Do any additional setup after loading the view.
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSimpleWay(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "FromViewController", bundle: nil)
        if let instanceVC = storyboard.instantiateViewController(withIdentifier: "FromViewController") as? FromViewController
        {
            self.navigationController?.pushViewController(instanceVC, animated: true)
        }
    }
    
    
    @IBAction func btnDelegate(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "DelegateViewController", bundle: nil)
        if let delegateVc = storyboard.instantiateViewController(withIdentifier: "DelegateViewController") as? DelegateViewController
        {
            self.navigationController?.pushViewController(delegateVc, animated: true)
        }
    }
    
    @IBAction func btnClosure(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "ClosureViewController", bundle: nil)
        if let closureVC = storyboard.instantiateViewController(withIdentifier: "ClosureViewController") as? ClosureViewController
        {
            self.navigationController?.pushViewController(closureVC, animated: true)
        }
    }
    
    @IBAction func btnNotification(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "NotificationViewController", bundle: nil)
        if let closureVC = storyboard.instantiateViewController(withIdentifier: "NotificationViewController") as? NotificationViewController
        {
            self.navigationController?.pushViewController(closureVC, animated: true)
        }
    }
}

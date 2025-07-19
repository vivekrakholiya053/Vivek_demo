//
//  TabbarViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 07/07/25.
//

import UIKit

class TabbarViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnCustomTabbar(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "CustomTabbar", bundle: nil)
        if let tabbarVC = storyboard.instantiateViewController(withIdentifier: "customTabbar") as? UITabBarController
        {
            self.navigationController?.pushViewController(tabbarVC, animated: true)
        }
    }
    
   
    @IBAction func btnInbuitTabbar(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "InBuiltTabbarViewController", bundle: nil)
        if let tabbarVC = storyboard.instantiateViewController(withIdentifier: "InBuiltTabbarViewController") as? InBuiltTabbarViewController
        {
            self.navigationController?.pushViewController(tabbarVC, animated: true)
        }
    }
    
}

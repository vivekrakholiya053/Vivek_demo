//
//  Week1ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class Week1ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnUIComponents(_ sender: UIButton) {
        
        let uiVC = UIComponentsViewController()
//        let UiController = UINavigationController(rootViewController: uiVC)
//        UiController.modalPresentationStyle = .fullScreen
//        self.present(UiController, animated: false)
        self.navigationController?.pushViewController(uiVC, animated: true)
    }
    
    @IBAction func btnNavigation(_ sender: UIButton) {
        
        let navigationVC = NavigationViewController()
//        let navController = UINavigationController(rootViewController: navgationVC)
//        navController.modalPresentationStyle = .fullScreen
//        self.present(navController, animated: false)
        self.navigationController?.pushViewController(navigationVC, animated: true)
        
    }
}

//
//  NavigationViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class NavigationViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Navigation Push/Pop"

        // Do any additional setup after loading the view.

    }

    @objc func backTapped() {
        self.dismiss(animated: true)
    }
  

    
    @IBAction func btnNavigate(_ sender: UIButton) {
        let secondVc = SecondViewController()
        let secondController = UINavigationController(rootViewController: secondVc)
        secondController.modalPresentationStyle = .fullScreen
        self.present(secondController, animated: true)
    }
}

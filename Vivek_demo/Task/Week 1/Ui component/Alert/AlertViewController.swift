//
//  AlertViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 03/07/25.
//

import UIKit

class AlertViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }

    @IBAction func btnAlert(_ sender: UIButton) {
        let alert = UIAlertController(title: "Alert Box", message: "Are sure want to delete?", preferredStyle: .alert)
        
        let okayButton = UIAlertAction(title: "Okay", style: .default)
        {_ in 
//            let vc = UIComponentsViewController()
            self.navigationController?.popToRootViewController(animated: true)
        }
        let cancleButton = UIAlertAction(title: "Cancel", style: .default)
        alert.addAction(okayButton)
        alert.addAction(cancleButton)
        self.present(alert, animated: true)
        
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnActionSheet(_ sender: UIButton) {
        let alert = UIAlertController(title: "Alert Box", message: "Are sure want to delete?", preferredStyle: .actionSheet)
        
        let okayButton = UIAlertAction(title: "Okay", style: .default)
        let cancleButton = UIAlertAction(title: "Cancel", style: .default)
        alert.addAction(okayButton)
        alert.addAction(cancleButton)
        self.present(alert, animated: true)
    }
}

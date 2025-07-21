//
//  SecondViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 03/07/25.
//

import UIKit

class SecondViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }


   
    @IBAction func btnPop(_ sender: UIButton) {
        
        self.navigationController?.popViewController(animated: true)
    }
    
}

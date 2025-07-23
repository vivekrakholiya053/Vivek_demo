//
//  Week4ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 23/07/25.
//

import UIKit

class Week4ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }


    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnApi(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "APIViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "APIViewController") as? APIViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
}

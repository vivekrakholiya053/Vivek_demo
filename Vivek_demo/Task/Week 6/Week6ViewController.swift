//
//  Week6ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 13/08/25.
//

import UIKit

class Week6ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }

    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnPlayer(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "PlayerViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "PlayerViewController") as? PlayerViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
}

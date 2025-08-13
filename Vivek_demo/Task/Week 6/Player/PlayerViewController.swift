//
//  PlayerViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 13/08/25.
//

import UIKit

class PlayerViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnAudio(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "AudioViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "AudioViewController") as? AudioViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
}

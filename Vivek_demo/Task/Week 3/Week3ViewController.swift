//
//  Week3ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class Week3ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSqliteDB(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "SQliteViewController", bundle: nil)
        if let sqliteVC = storyboard.instantiateViewController(withIdentifier: "SQliteViewController") as? SQliteViewController
        {
            self.navigationController?.pushViewController(sqliteVC, animated: true)
        }
    }
    
    @IBAction func btnLocalDB(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "localDBViewController", bundle: nil)
        if let localVC = storyboard.instantiateViewController(withIdentifier: "localDBViewController") as? localDBViewController
        {
            self.navigationController?.pushViewController(localVC, animated: true)
        }
    }
    
    @IBAction func btnGestures(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "GesturesViewController", bundle: nil)
        if let gesVC = storyboard.instantiateViewController(withIdentifier: "GesturesViewController") as? GesturesViewController
        {
            self.navigationController?.pushViewController(gesVC, animated: true)
        }
    }
    
    @IBAction func btnUserDefaluts(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "UserDefaultsViewController", bundle: nil)
        if let gesVC = storyboard.instantiateViewController(withIdentifier: "UserDefaultsViewController") as? UserDefaultsViewController
        {
            self.navigationController?.pushViewController(gesVC, animated: true)
        }
    }
    
}

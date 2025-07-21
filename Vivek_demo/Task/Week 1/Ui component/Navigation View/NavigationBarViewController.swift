//
//  NavigationBarViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class NavigationBarViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()


    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnAdd(_ sender: UIBarButtonItem) {
        let addUser = UIAction(title: "Add User",image: UIImage(systemName: "plus")){
            _ in
            let alert = UIAlertController(title: "Add User", message: "You tapped the Add user button.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            alert.addAction(UIAlertAction(title: "cancle", style: .cancel))

            self.present(alert, animated: true)
        }
        
        let contact = UIAction(title: "Contact",image: UIImage(systemName: "person.crop.circle")){
            _ in
            let alert = UIAlertController(title: "Contact", message: "You tapped the Contact button.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            alert.addAction(UIAlertAction(title: "cancle", style: .cancel))

            self.present(alert, animated: true)
        }
        let menu = UIMenu(title: "choose action",children: [addUser,contact])
        sender.menu = menu
        
    }
}

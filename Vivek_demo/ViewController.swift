//
//  ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 01/07/25.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.setNavigationBarHidden(true, animated: true)

    }

    @IBAction func week1(_ sender: UIButton) {
        
        let week1VC = Week1ViewController()
        self.navigationController?.pushViewController(week1VC, animated: true)
    }
    
    @IBAction func week2(_ sender: UIButton) {
        let week2VC = Week2ViewController()
        self.navigationController?.pushViewController(week2VC, animated: true)
    }
    
    @IBAction func week3(_ sender: UIButton) {
        let week3VC = Week3ViewController()
        self.navigationController?.pushViewController(week3VC, animated: true)
    }
    
    @IBAction func week4(_ sender: UIButton) {
        let week4VC = Week4ViewController()
        self.navigationController?.pushViewController(week4VC, animated: true)
    }
    
    @IBAction func week5(_ sender: UIButton) {
        let week5VC = Week5ViewController()
        self.navigationController?.pushViewController(week5VC, animated: true)
    }
    
    
    @IBAction func btnFirebase(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "FirebaseViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "FirebaseViewController") as? FirebaseViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
    
    @IBAction func btnLocalization(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "localizationViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "localizationViewController") as? localizationViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
    
    @IBAction func btnFlowLayout(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "CollectionFlowLayoutViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "CollectionFlowLayoutViewController") as? CollectionFlowLayoutViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    //    override func viewWillAppear(_ animated: Bool) {
//        super.viewWillAppear(animated)
//        print("ViewWillAppear")
//    }
//    
//    override func viewDidAppear(_ animated: Bool) {
//        super.viewDidAppear(animated)
//        print("viewDidAppear")
//    }
//    
//    override func viewWillLayoutSubviews() {
//        super.viewWillLayoutSubviews()
//        print("View will layout subview")
//    }
//    
//    override func viewDidLayoutSubviews() {
//        super.viewDidLayoutSubviews()
//        print("View did layout Subview")
//    }
//    
//    override func viewWillDisappear(_ animated: Bool) {
//        super.viewWillDisappear(animated)
//        print("view will disppear")
//    }
//    
//    override func viewDidDisappear(_ animated: Bool) {
//        super.viewDidDisappear(animated)
//        print("View did disappear")
//    }
//    
//    
}


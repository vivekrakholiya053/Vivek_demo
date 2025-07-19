//
//  UIComponentsViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class UIComponentsViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationController?.setNavigationBarHidden(true, animated: true)
//        self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Back", style: .plain, target: self, action: #selector(backButton))
        
    }
    
    @objc
    func backButton()
    
    {
        self.dismiss(animated: true)
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnLbl(_ sender: UIButton) {
        
        let btn = ButtonLabelViewController()
//        let btnController = UINavigationController(rootViewController: btn)
//        btnController.modalPresentationStyle = .fullScreen
//        self.present(btnController, animated: false)
        self.navigationController?.pushViewController(btn, animated: true)
    }
    
    @IBAction func btnSegment(_ sender: UIButton) {
        let segment = SegmentViewController()
//        let segVC = UINavigationController(rootViewController: segment)
//        segVC.modalPresentationStyle = .fullScreen
//        self.present(segVC, animated: true)
        self.navigationController?.pushViewController(segment, animated: true)

    }
    @IBAction func btnTextField(_ sender: UIButton) {
        
        let txtfield = TextFieldViewController()
//        let txtVC = UINavigationController(rootViewController: txtfield)
//        txtVC.modalPresentationStyle = .fullScreen
//        self.present(txtVC, animated: true)
        self.navigationController?.pushViewController(txtfield, animated: true)

    }
    
    @IBAction func btnSwitch(_ sender: UIButton) {
        
        let switchVc = switch_stepperViewController()
//        let switchController = UINavigationController(rootViewController: switchVc)
//        switchController.modalPresentationStyle = .fullScreen
//        self.present(switchController, animated: true)
        self.navigationController?.pushViewController(switchVc, animated: true)

    }
    
    @IBAction func btnImage(_ sender: UIButton) {
        let image = ImageViewController()
//        let imageController = UINavigationController(rootViewController: image)
//        imageController.modalPresentationStyle = .fullScreen
//        self.present(imageController, animated: true)
        self.navigationController?.pushViewController(image, animated: true)

    }
    
    
    @IBAction func btnTable(_ sender: UIButton) {
        let table = TableViewController()
//        let tableController = UINavigationController(rootViewController: table)
//        tableController.modalPresentationStyle = .fullScreen
//        self.present(tableController,animated: true)
        self.navigationController?.pushViewController(table, animated: true)

    }
    
    
    @IBAction func btnCollection(_ sender: UIButton) {
        let collection = CollectionViewController()
//        let CollectionController = UINavigationController(rootViewController: collection)
//        CollectionController.modalPresentationStyle = .fullScreen
//        self.present(CollectionController,animated: true)
        self.navigationController?.pushViewController(collection, animated: true)

    }
    
    
    @IBAction func btnDatePicker(_ sender: UIButton) {
        let date = DatePickerViewController()
//        let datecontroller = UINavigationController(rootViewController: date)
//        datecontroller.modalPresentationStyle = .fullScreen
//        self.present(datecontroller,animated: true)
        self.navigationController?.pushViewController(date, animated: true)

    }
    
    
    @IBAction func btnNavigation(_ sender: UIButton) {
        let nav = NavigationBarViewController()
//        let navcontroller = UINavigationController(rootViewController: nav)
//        navcontroller.modalPresentationStyle = .fullScreen
//        self.present(navcontroller, animated: true)
        self.navigationController?.pushViewController(nav, animated: true)

    }
    
 
    @IBAction func btnStackComponent(_ sender: UIButton) {
        let stack = StackComponentViewController()
//        let stackcontroller = UINavigationController(rootViewController: stack)
//        stackcontroller.modalPresentationStyle = .fullScreen
//        self.present(stackcontroller, animated: true)
        self.navigationController?.pushViewController(stack, animated: true)

    }
    
    
    @IBAction func btnAlert(_ sender: UIButton) {
        let alert = AlertViewController()
        self.navigationController?.pushViewController(alert, animated: true)
    }
}

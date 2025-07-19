//
//  InBuiltTabbarViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 08/07/25.
//

import UIKit

class InBuiltTabbarViewController: UIViewController ,UITabBarDelegate{
    
    
    @IBOutlet weak var tabbarView: UIView!
    @IBOutlet weak var contentView: UIView!
    
    @IBOutlet weak var lblSetting: UILabel!
    @IBOutlet weak var lblContact: UILabel!
    @IBOutlet weak var lblProfile: UILabel!
    @IBOutlet weak var lblSearch: UILabel!
    @IBOutlet weak var lblHome: UILabel!
    
    @IBOutlet weak var btnSetting: UIButton!
    @IBOutlet weak var btnContact: UIButton!
    @IBOutlet weak var btnProfile: UIButton!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var btnHome: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        designableTabbar()
        selectTab(index: 0)
        navigationController?.setNavigationBarHidden(true, animated: true)

    }
    
    @IBAction func btnBackl(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    func designableTabbar()
    {
        tabbarView.layer.cornerRadius = tabbarView.frame.size.height / 2
        tabbarView.clipsToBounds = true
        
    }
    
    @IBAction func btnTabbarItem(_ sender: UIButton) {
        selectTab(index: sender.tag)
    }
    
    func selectTab(index: Int) {
        contentView.subviews.forEach { $0.removeFromSuperview() }
        
        var selectedVC: UIViewController?
        
        switch index {
        case 0:
            selectedVC = storyboard?.instantiateViewController(withIdentifier: "HomeViewController") as? HomeViewController
            highlightTab(selected: btnHome, label: lblHome)
        case 1:
            selectedVC = storyboard?.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController
            highlightTab(selected: btnSearch, label: lblSearch)
        case 2:
            selectedVC = storyboard?.instantiateViewController(withIdentifier: "UserProfileViewController") as? UserProfileViewController
            highlightTab(selected: btnProfile, label: lblProfile)
        case 3:
            selectedVC = storyboard?.instantiateViewController(withIdentifier: "ContactViewController") as? ContactViewController
            highlightTab(selected: btnContact, label: lblContact)
        case 4:
            selectedVC = storyboard?.instantiateViewController(withIdentifier: "SettingViewController") as? SettingViewController
            highlightTab(selected: btnSetting, label: lblSetting)
        default:
            return
        }

        if let vc = selectedVC {
            addChild(vc)
            vc.view.frame = contentView.bounds
            contentView.addSubview(vc.view)
            vc.didMove(toParent: self)
        }
    }

    func highlightTab(selected: UIButton, label: UILabel) {
        let buttons = [btnHome, btnSearch, btnProfile, btnContact, btnSetting]
        let labels = [lblHome, lblSearch, lblProfile, lblContact, lblSetting]
        
        buttons.forEach { $0?.tintColor = .white }
        labels.forEach { $0?.textColor = .white }

        selected.tintColor = .orange
        label.textColor = .orange
    }
    
}

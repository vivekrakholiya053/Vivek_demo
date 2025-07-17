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
    }
    
    func designableTabbar()
    {
        tabbarView.layer.cornerRadius = tabbarView.frame.size.height / 2
        tabbarView.clipsToBounds = true
        
    }
    
    @IBAction func btnTabbarItem(_ sender: UIButton) {
                if sender.tag == 0
                {
                    guard let home = storyboard?.instantiateViewController(withIdentifier: "HomeViewController") as? HomeViewController else {return }
                    contentView.addSubview(home.view)
                    home.didMove(toParent: self)
                    btnHome.tintColor = .orange
                    lblHome.textColor = .orange
                    btnSearch.tintColor = .white
                    lblSearch.textColor = .white
                    btnProfile.tintColor = .white
                    lblProfile.textColor = .white
                    btnContact.tintColor = .white
                    lblContact.textColor = .white
                    btnSetting.tintColor = .white
                    lblSetting.textColor = .white
                }
                else if sender.tag == 1
                {
                    guard let search = storyboard?.instantiateViewController(withIdentifier: "SearchViewController") as? SearchViewController else {return }
                    contentView.addSubview(search.view)
                    search.didMove(toParent: self)
                    btnSearch.tintColor = .orange
                    lblSearch.textColor = .orange
                    btnHome.tintColor = .white
                    lblHome.textColor = .white
                    btnProfile.tintColor = .white
                    lblProfile.textColor = .white
                    btnContact.tintColor = .white
                    lblContact.textColor = .white
                    btnSetting.tintColor = .white
                    lblSetting.textColor = .white
                }
                else if sender.tag == 2
                {
                    guard let contact = storyboard?.instantiateViewController(withIdentifier: "UserProfileViewController") as? UserProfileViewController else {return }
                    contentView.addSubview(contact.view)
                    contact.didMove(toParent: self)
                    btnProfile.tintColor = .orange
                    lblProfile.textColor = .orange
                    btnSearch.tintColor = .white
                    lblSearch.textColor = .white
                    btnHome.tintColor = .white
                    lblHome.textColor = .white
                    btnContact.tintColor = .white
                    lblContact.textColor = .white
                    btnSetting.tintColor = .white
                    lblSetting.textColor = .white
                }
                else if sender.tag == 3
                {
                    guard let contact = storyboard?.instantiateViewController(withIdentifier: "ContactViewController") as? ContactViewController else {return }
                    contentView.addSubview(contact.view)
                    contact.didMove(toParent: self)
                    btnContact.tintColor = .orange
                    lblContact.textColor = .orange
                    btnSearch.tintColor = .white
                    lblSearch.textColor = .white
                    btnHome.tintColor = .white
                    lblHome.textColor = .white
                    btnProfile.tintColor = .white
                    lblProfile.textColor = .white
                    btnSetting.tintColor = .white
                    lblSetting.textColor = .white
                }
                else if sender.tag == 4
                {
                    guard let more = storyboard?.instantiateViewController(withIdentifier: "SettingViewController") as? SettingViewController else {return }
                    contentView.addSubview(more.view)
                    more.didMove(toParent: self)
                    btnSetting.tintColor = .orange
                    lblSetting.textColor = .orange
                    btnSearch.tintColor = .white
                    lblSearch.textColor = .white
                    btnHome.tintColor = .white
                    lblHome.textColor = .white
                    btnProfile.tintColor = .white
                    lblProfile.textColor = .white
                    btnContact.tintColor = .white
                    lblContact.textColor = .white
                }
            }
        
}

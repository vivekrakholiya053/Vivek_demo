//
//  localizationViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 19/08/25.
//

import UIKit

class localizationViewController: UIViewController {

    @IBOutlet weak var segment: UISegmentedControl!
    @IBOutlet weak var lblLname: UILabel!
    @IBOutlet weak var lblFname: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnSegment(_ sender: UISegmentedControl) {
        
        if(segment.selectedSegmentIndex == 0)
        {
            changeLanguage(strLan: "en")
        }
        else if segment.selectedSegmentIndex == 1
        {
            changeLanguage(strLan: "hi")
        }
        else{
            changeLanguage(strLan: "gu")
        }
    }
    
    func changeLanguage(strLan:String)
    {
        lblFname.text = "FirstNameKey".localizableString(loc: strLan)
        lblLname.text = "lastNameKey".localizableString(loc: strLan)
    }
}

extension String{
    func localizableString(loc:String) -> String
    {
        let path = Bundle.main.path(forResource: loc, ofType: "lproj")
        let bundle = Bundle(path: path!)
        return NSLocalizedString(self, bundle: bundle!, comment: "")
    }
}

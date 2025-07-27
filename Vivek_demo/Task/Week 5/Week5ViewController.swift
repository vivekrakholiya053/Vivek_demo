//
//  Week5ViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 26/07/25.
//

import UIKit

class Week5ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

       
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnLocation(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "locationManager", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "locationManagerViewController") as? locationManagerViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    

    @IBAction func btnSlider(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "SliderViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "SliderViewController") as? SliderViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
    @IBAction func btnSend(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "sendViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "sendViewController") as? sendViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
}

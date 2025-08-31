//
//  FirebaseViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 17/08/25.
//

import UIKit

class FirebaseViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnFirebaseAuth(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "FirebaseAuthenticationViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "FirebaseAuthenticationViewController") as? FirebaseAuthenticationViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
    @IBAction func btnREaltimeDatabase(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "RealtimeDatabaseViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "RealtimeDatabaseViewController") as? RealtimeDatabaseViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
    @IBAction func btnFirestoreDatabase(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "FirestoreDatabaseViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "FirestoreDatabaseViewController") as? FirestoreDatabaseViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
    @IBAction func btnLocalNotification(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "localnotificationViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "localnotificationViewController") as? localnotificationViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
    
    @IBAction func btnLocalNotification2(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "LocalNotificationTimeSceduleViewController", bundle: nil)
        if let apiVC = storyboard.instantiateViewController(withIdentifier: "LocalNotificationTimeSceduleViewController") as? LocalNotificationTimeSceduleViewController
        {
            self.navigationController?.pushViewController(apiVC, animated: true)
        }
    }
}

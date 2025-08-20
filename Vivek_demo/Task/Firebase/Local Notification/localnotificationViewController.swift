//
//  localnotificationViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 18/08/25.
//

import UIKit
import UserNotifications

class localnotificationViewController: UIViewController,UNUserNotificationCenterDelegate {

    let notificationCenter = UNUserNotificationCenter.current()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        notificationCenter.delegate = self
        notificationCenter.requestAuthorization(options: [.alert,.badge,.sound]) { success, error in
        }
    }
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnNotification(_ sender: UIButton) {
        
       let content = UNMutableNotificationContent()
        content.title = "Local Notification Example"
        content.body = "This is my first local notification"
        content.badge = 1
        content.sound = UNNotificationSound.default
        
        let url = Bundle.main.url(forResource: "strangetThings", withExtension: "jpg")
        let attachment = try! UNNotificationAttachment(identifier: "image", url: url!)
        content.attachments = [attachment]
        
        let trigger = UNTimeIntervalNotificationTrigger.init(timeInterval: 1, repeats: false)
        let identifire = "Main Identifire"
        let request = UNNotificationRequest.init(identifier: identifire, content: content, trigger: trigger)
        notificationCenter.add(request){
            error in
            print("Error")
        }
        
        let like = UNNotificationAction(identifier: "Like", title: "Like", options: .foreground)
        let delete = UNNotificationAction(identifier: "Delete", title: "Delete", options: .destructive)
        let categoty = UNNotificationCategory.init(identifier: content.categoryIdentifier, actions: [like,delete], intentIdentifiers: [])
        notificationCenter.setNotificationCategories([categoty])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.alert,.badge,.sound])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let secondVC = self.storyboard?.instantiateViewController(identifier: "NotificationPageViewController") as! NotificationPageViewController
        self.navigationController?.pushViewController(secondVC, animated: true)
    }
    
}

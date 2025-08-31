//
//  LocalNotificationTimeSceduleViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 26/08/25.
//

import UIKit
import UserNotifications

class LocalNotificationTimeSceduleViewController: UIViewController, UNUserNotificationCenterDelegate {

    let notification = UNUserNotificationCenter.current()
    @IBOutlet weak var tableView: UITableView!
    var reminder = [modelReminder]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        getData()
        
        notification.delegate = self
        notification.requestAuthorization(options: [.alert,.badge,.sound]) { granted, error in
            if granted{
                print("Permission Granted..!")
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getData()
        tableView.reloadData()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnAdd(_ sender: UIButton) {
        let addVC = self.storyboard?.instantiateViewController(withIdentifier: "createNotificationViewController") as! createNotificationViewController
        self.navigationController?.pushViewController(addVC, animated: true)
    }

    func getData() {
        if let userData = UserDefaults.standard.value(forKey: "reminderDetails") as? Data,
           let decoded = try? JSONDecoder().decode([modelReminder].self, from: userData) {
            reminder = decoded
            for item in reminder {
                scheduleNotification(reminder: item)
            }
        } else {
            reminder = []
        }
    }
    
    func scheduleNotification(reminder: modelReminder) {
        let content = UNMutableNotificationContent()
        content.title = "Reminder"
        content.body = reminder.name
        content.sound = .default
        
        guard let triggerDate = Calendar.current.date(byAdding: .minute, value: -5, to: reminder.time) else {
            return
        }
        
        let triggerComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        
        notification.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            } else {
                print("Notification scheduled at: \(triggerDate)")
            }
        }
    }

    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.alert,.badge,.list])
    }
}

extension LocalNotificationTimeSceduleViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return reminder.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "detailCell",for: indexPath)
        let item = reminder[indexPath.row]
        cell.textLabel?.text = item.name

        let formatter = DateFormatter()
        formatter.timeStyle = .short

        cell.detailTextLabel?.text = formatter.string(from: item.time)
        
        return cell
    }
}

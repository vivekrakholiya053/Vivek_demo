//
//  createNotificationViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 26/08/25.
//

import UIKit

class createNotificationViewController: UIViewController {

    @IBOutlet weak var txtName: UITextField!
    @IBOutlet weak var datePicker: UIDatePicker!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction func btnSave(_ sender: UIButton) {
        guard let name = txtName.text, !name.isEmpty else { return }
        
        let newReminder = modelReminder(name: name, time: datePicker.date)
        saveReminder(newReminder)
        
        self.navigationController?.popViewController(animated: true)
    }
    
    // UserDefaults me save karna
    func saveReminder(_ reminder: modelReminder) {
        var reminders = loadReminders()
        reminders.append(reminder)
        
        if let encoded = try? JSONEncoder().encode(reminders) {
            UserDefaults.standard.set(encoded, forKey: "reminderDetails")
        }
    }
    
    func loadReminders() -> [modelReminder] {
        if let userData = UserDefaults.standard.value(forKey: "reminderDetails") as? Data,
           let decoded = try? JSONDecoder().decode([modelReminder].self, from: userData) {
            return decoded
        }
        return []
    }
}

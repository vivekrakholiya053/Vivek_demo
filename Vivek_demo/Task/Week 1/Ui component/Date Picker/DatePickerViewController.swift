//
//  DatePickerViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class DatePickerViewController: UIViewController {

    @IBOutlet weak var lbl: UILabel!
    @IBOutlet weak var segment: UISegmentedControl!
    @IBOutlet weak var datePicker: UIDatePicker!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }

    @IBAction func segmentTapped(_ sender: UISegmentedControl) {
        
        if(segment.selectedSegmentIndex == 0)
        {
            datePicker.preferredDatePickerStyle = .automatic
        }
        else if segment.selectedSegmentIndex == 1
        {
            datePicker.preferredDatePickerStyle = .wheels
        }
        else if segment.selectedSegmentIndex == 2
        {
            datePicker.preferredDatePickerStyle = .compact
        }
        else if segment.selectedSegmentIndex == 3
        {
            datePicker.preferredDatePickerStyle = .inline
        }
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func dateTapped(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        let selectedDate = formatter.string(from: datePicker.date)
        
        lbl.text = "Selected Date is = \(selectedDate)"
    }
}

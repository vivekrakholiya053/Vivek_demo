//
//  SegmentViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class SegmentViewController: UIViewController {

    @IBOutlet weak var lbl: UILabel!
    @IBOutlet weak var segmentView: UISegmentedControl!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Segment"
        
        segmentTapped()
        
    }

    @IBAction func valueChanged(_ sender: UISegmentedControl) {
        
        segmentTapped()
    }
    
       func segmentTapped()
    {
        if segmentView.selectedSegmentIndex == 0
        {
            lbl.text = "selected segment is First"
        }
        else if segmentView.selectedSegmentIndex == 1
        {
            lbl.text = "selected segment is Second"
        }
        else if  segmentView.selectedSegmentIndex == 2
        {
            lbl.text = "selected segment is Third"
        }
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
   
}

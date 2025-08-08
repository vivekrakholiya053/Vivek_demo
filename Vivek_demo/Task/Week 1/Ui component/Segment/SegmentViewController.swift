//
//  SegmentViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class SegmentViewController: UIViewController {

    @IBOutlet weak var viewColorChange: UIView!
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
            viewColorChange.backgroundColor = .red
        }
        else if segmentView.selectedSegmentIndex == 1
        {
            viewColorChange.backgroundColor = .green
        }
        else if  segmentView.selectedSegmentIndex == 2
        {
            viewColorChange.backgroundColor = .yellow
        }
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
   
}

//
//  TableViewCell.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 15/07/25.
//

import UIKit

class TableViewCell: UITableViewCell {

    
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var lnlName: UILabel!
    @IBOutlet weak var imgView: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        
        imgView.layer.cornerRadius = imgView.frame.size.height / 2
        imgView.clipsToBounds = true
    }

}

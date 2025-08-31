//
//  SaveDataTableViewCell.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 31/08/25.
//

import UIKit

class SaveDataTableViewCell: UITableViewCell {

    @IBOutlet weak var lblContactNo: UILabel!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var imgView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

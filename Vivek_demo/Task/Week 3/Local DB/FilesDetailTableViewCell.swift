//
//  FilesDetailTableViewCell.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 19/07/25.
//

import UIKit

class FilesDetailTableViewCell: UITableViewCell {

    @IBOutlet weak var imgView: UIImageView!
    
    @IBOutlet weak var btnDownload: UIButton!
    @IBOutlet weak var lblFiles: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}

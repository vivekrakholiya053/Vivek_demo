//
//  APITableViewCell.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 23/07/25.
//

import UIKit

class APITableViewCell: UITableViewCell {
    
    
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var imgView: lazyLoadingView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        imgView.layer.cornerRadius = imgView.frame.size.height / 2
        imgView.clipsToBounds = true
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }

}

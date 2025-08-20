//
//  RealtimeDatabaseTableViewCell.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 17/08/25.
//

import UIKit

class RealtimeDatabaseTableViewCell: UITableViewCell {
    
    @IBOutlet weak var lblEmail: UILabel!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var imgView: UIImageView!
    
    var chatModel : chatModel?{
        didSet{
            lblName.text = chatModel?.name
            lblEmail.text = chatModel?.email
            
            if let base64String = chatModel?.profileImage,
               let imageData = Data(base64Encoded: base64String),
               let image = UIImage(data: imageData) {
                imgView.image = image
            } else {
                imgView.image = UIImage(systemName: "person.circle")
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
}

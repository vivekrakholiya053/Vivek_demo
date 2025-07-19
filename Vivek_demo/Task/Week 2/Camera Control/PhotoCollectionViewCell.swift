//
//  PhotoCollectionViewCell.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 09/07/25.
//

import UIKit

class PhotoCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var imageView: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        
        imageView.layer.cornerRadius = 15
        imageView.clipsToBounds = true
    }
    
}
    

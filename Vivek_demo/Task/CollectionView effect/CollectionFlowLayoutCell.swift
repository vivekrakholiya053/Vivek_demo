//
//  CollectionFlowLayoutCell.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 23/08/25.
//

import UIKit

class CollectionFlowLayoutCell: UICollectionViewCell {

    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var lblName: UILabel!
    @IBOutlet weak var imgView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.cornerRadius = 20
        mainView.layer.shadowColor = UIColor.white.cgColor
        mainView.layer.shadowOpacity = 1.0
        mainView.layer.shadowOffset = .zero
        mainView.layer.shouldRasterize = true
    }

}

//
//  lazyLoadingView.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 24/07/25.
//

import Foundation
import UIKit
import Kingfisher

class lazyLoadingView : UIImageView{
    
    func loadImage(from ImageUrl:URL)
    {
        DispatchQueue.global().async{
            [weak self] in
            if let imageData = try? Data(contentsOf: ImageUrl)
            {
                if let image = UIImage(data:imageData){
                    DispatchQueue.main.async {
                        self?.image = image
                    }
                }
            }
        }
    }
}

//
//  CollectionViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 02/07/25.
//

import UIKit

class CollectionViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate,UICollectionViewDelegateFlowLayout {
    
    @IBOutlet weak var collectionView: UICollectionView!
    let arrName = ["Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry","Apple","Banana","Mango","Orange","charry"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrName.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)

        for subview in cell.contentView.subviews {
            subview.removeFromSuperview()
        }

        let nameLabel = UILabel(frame: cell.bounds)
        nameLabel.text = arrName[indexPath.item]
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 0
        nameLabel.lineBreakMode = .byWordWrapping
        nameLabel.font = UIFont.systemFont(ofSize: 14)

        cell.contentView.addSubview(nameLabel)

        cell.backgroundColor = .systemTeal
        cell.layer.cornerRadius = 10
        cell.clipsToBounds = true

        return cell
    }

    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let itemsPerRow: CGFloat = 3
        let spacing: CGFloat = 7
        let totalSpacing = (itemsPerRow - 1) * spacing + 26
        let width = (collectionView.bounds.width - totalSpacing) / itemsPerRow
        return CGSize(width: width, height: width)
    }

    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 7
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
    }
}

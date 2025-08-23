//
//  CollectionFlowLayoutViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 23/08/25.
//

import UIKit
struct ModelCollectionFlowLayout {
    var title:String = ""
    var image:UIImage!
}

class CollectionFlowLayoutViewController: UIViewController {

    var arrData = [ModelCollectionFlowLayout]()

    @IBOutlet weak var collectionView: UICollectionView!
    override func viewDidLoad() {
        super.viewDidLoad()
        collectData()
        collectionView.register(UINib(nibName: "CollectionFlowLayoutCell", bundle: nil), forCellWithReuseIdentifier: "cell")
        
        let flowLayour = UPCarouselFlowLayout()
        flowLayour.itemSize = CGSize(width: UIScreen.main.bounds.size.width - 60.0, height: collectionView.frame.size.height)
        flowLayour.scrollDirection = .horizontal
        flowLayour.sideItemScale = 0.8
        flowLayour.sideItemAlpha = 1.0
        flowLayour.spacingMode = .fixed(spacing: 5.0)
        collectionView.collectionViewLayout = flowLayour
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    func collectData(){
        arrData = [
        ModelCollectionFlowLayout(title: "Uttrayan", image: UIImage(named: "Uttrayan")),
        ModelCollectionFlowLayout(title: "Janmastami", image:  UIImage(named: "janmastami")),
        ModelCollectionFlowLayout(title: "Ganesh", image:  UIImage(named: "ganesh")),
        ModelCollectionFlowLayout(title: "Diwali", image:  UIImage(named: "diwali")),
        ModelCollectionFlowLayout(title: "Navratri", image:  UIImage(named: "garba")),
        ModelCollectionFlowLayout(title: "Kartik Puja", image:  UIImage(named: "kartikpuja")),
        ModelCollectionFlowLayout(title: "Rath Yatra", image:  UIImage(named: "rathyatra")),
        ]
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let layout = self.collectionView.collectionViewLayout as! UPCarouselFlowLayout
        let pageSide = (layout.scrollDirection == .horizontal) ? self.pageSize.width : self.pageSize.height
        let offset = (layout.scrollDirection == .horizontal) ? scrollView.contentOffset.x : scrollView.contentOffset.y
        currentPage = Int(floor((offset - pageSide / 2) / pageSide) + 1)
    }
    fileprivate var currentPage: Int = 0 {
        didSet {
            print("page at centre = \(currentPage)")
        }
    }
    
    fileprivate var pageSize: CGSize {
        let layout = self.collectionView.collectionViewLayout as! UPCarouselFlowLayout
        var pageSize = layout.itemSize
        if layout.scrollDirection == .horizontal {
            pageSize.width += layout.minimumLineSpacing
        } else {
            pageSize.height += layout.minimumLineSpacing
        }
        return pageSize
    }
  

}

extension CollectionFlowLayoutViewController:UICollectionViewDataSource
{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return arrData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as! CollectionFlowLayoutCell
        
        cell.imgView.image = arrData[indexPath.row].image
        cell.lblName.text = arrData[indexPath.row].title
        return cell
    }
    
    
}

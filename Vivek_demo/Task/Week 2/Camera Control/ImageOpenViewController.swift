//
//  ImageOpenViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 18/07/25.
//

import UIKit

class ImageOpenViewController: UIViewController,UICollectionViewDelegate,UICollectionViewDataSource {

    private var appDelegate: AppDelegate {
            return UIApplication.shared.delegate as! AppDelegate
        }
    @IBOutlet weak var collectionView: UICollectionView!
    var imageArr : [UIImage] = []
    var selectedImage : UIImage?
    var selectedIndex : Int?
    private var hasScrolledToIndex = false
    override func viewDidLoad() {
        super.viewDidLoad()

//        imageArr.append(selectedImage!)
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            
            if !hasScrolledToIndex {
                let indexPath = IndexPath(item: selectedIndex!, section: 0)
                collectionView.scrollToItem(at: indexPath, at: .centeredHorizontally, animated: false)
                hasScrolledToIndex = true
            }
        }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        print(imageArr.count)
        return appDelegate.imgArr1.count
        
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as! ImageScrollCollectionViewCell
        
        cell.imageView.image = appDelegate.imgArr1[indexPath.row]
        
        return cell
    }
    
}

extension ImageOpenViewController:UICollectionViewDelegateFlowLayout
{
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: collectionView.frame.height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
}

//
//  PhotoCollectionViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 09/07/25.
//

import UIKit

class PhotoCollectionViewController: UIViewController,UICollectionViewDataSource,UICollectionViewDelegate,
UIImagePickerControllerDelegate & UINavigationControllerDelegate {
    
    
    @IBOutlet weak var collectionView: UICollectionView!
    var receivedImages = [UIImage]()

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.delegate = self
        collectionView.dataSource = self
        
        navigationItem.setHidesBackButton(true, animated: true)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return receivedImages.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as! PhotoCollectionViewCell
        
        cell.imageView.image = receivedImages[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let openPhoto = self.storyboard?.instantiateViewController(withIdentifier: "ImageOpenViewController") as! ImageOpenViewController
        
        openPhoto.selectedImage = receivedImages[indexPath.row]
       
        self.navigationController?.pushViewController(openPhoto, animated: true)
    }
    
    @IBAction func btnCancel(_ sender: UIBarButtonItem) {
        self.navigationController?.popViewController(animated: true)
    }
     
    @IBAction func btnVideo(_ sender: UIButton) {
        let videoVC = self.storyboard?.instantiateViewController(withIdentifier: "VideoPlayerViewController") as! VideoPlayerViewController
        self.navigationController?.pushViewController(videoVC, animated: true)
    }
}

extension PhotoCollectionViewController:UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let itemsPerRow: CGFloat = 4
        let spacing: CGFloat = 2
        let totalSpacing = (itemsPerRow - 1) * spacing + 30
        let width = (collectionView.bounds.width - totalSpacing) / itemsPerRow
        return CGSize(width: width, height: width)
    }

    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 2
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
    }

}

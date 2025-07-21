//
//  PhotoCollectionViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 09/07/25.
//

import UIKit

class PhotoCollectionViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate,
UIImagePickerControllerDelegate & UINavigationControllerDelegate {

    @IBOutlet weak var collectionView: UICollectionView!
    var receivedImages = [UIImage]()

    var receivedVideoURLs: [URL]?

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.delegate = self
        collectionView.dataSource = self

        navigationItem.setHidesBackButton(true, animated: true)
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = .zero
        }

    }


    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return receivedImages.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as! PhotoCollectionViewCell

        let image = receivedImages[indexPath.row]
        cell.imageView.image = image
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
        if let videoCollectionVC = self.storyboard?.instantiateViewController(withIdentifier: "VideoCollectionViewController") as? VideoCollectionViewController {

            if let urls = receivedVideoURLs, !urls.isEmpty {
                videoCollectionVC.videoURLs = urls
            } else if let cameraVC = self.navigationController?.viewControllers.first(where: { $0 is CameraViewController }) as? CameraViewController {
                videoCollectionVC.videoURLs = cameraVC.recordedVideos
            } else {
                print("Error: No video URLs found to display in VideoCollectionViewController.")
                let alert = UIAlertController(title: "No Videos", message: "No videos recorded yet.", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
                present(alert, animated: true, completion: nil)
                return
            }

            self.navigationController?.pushViewController(videoCollectionVC, animated: true)
        } else {
            print("Error: Could not instantiate VideoCollectionViewController from storyboard.")
        }
    }
}

extension PhotoCollectionViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let itemsPerRow: CGFloat = 4
        let spacing: CGFloat = 5
        let totalSpacing = (itemsPerRow - 1) * spacing + 30
        let width = (collectionView.bounds.width - totalSpacing) / itemsPerRow
        return CGSize(width: width, height: width)
    }


    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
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

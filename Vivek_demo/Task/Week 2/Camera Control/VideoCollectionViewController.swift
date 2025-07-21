import UIKit
import AVFoundation
import AVKit


class VideoCollectionViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    @IBOutlet weak var collectionView: UICollectionView!
    var videoURLs: [URL] = []
    var receivedImages = [UIImage]()
    var onThumbnailsLoaded: (() -> Void)?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.delegate = self
        collectionView.dataSource = self
        navigationItem.setHidesBackButton(true, animated: true)
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = .zero
        }

    }

    @IBAction func btnCancel(_ sender: UIBarButtonItem) {
        self.navigationController?.popViewController(animated: true)
    }

    @IBAction func btnPhotos(_ sender: UIButton) {
        print("btn Photos clicked..!")

        guard let photoVc = self.storyboard?.instantiateViewController(identifier: "PhotoCollectionViewController") as? PhotoCollectionViewController else {
            print("Error: Could not instantiate PhotoCollectionViewController. Check its Storyboard ID.")
            return
        }
        var capturedPhotos: [UIImage] = []

        if let cameraVC = self.navigationController?.viewControllers.first(where: { $0 is CameraViewController }) as? CameraViewController {
            capturedPhotos = cameraVC.imgArr
        } else {
           
            if !receivedImages.isEmpty {
                capturedPhotos = receivedImages
            }
        }

        if capturedPhotos.isEmpty {
            print("No photos found to display.")
            let alert = UIAlertController(title: "No Photos", message: "No photos have been captured yet.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }

        photoVc.receivedImages = capturedPhotos

        self.navigationController?.pushViewController(photoVc, animated: true)
    }


    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return videoURLs.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "VideoCell", for: indexPath) as! VideoCollectionViewCell
            let videoURL = videoURLs[indexPath.row]
            
            DispatchQueue.global().async {
                if let thumbnail = self.generateThumbnail(for: videoURL) {
                    DispatchQueue.main.async {
                        cell.imageView.image = thumbnail
                        
                        if indexPath.row == self.videoURLs.count - 1 {
                            self.onThumbnailsLoaded?()
                            self.onThumbnailsLoaded = nil
                        }
                    }
                }
        }
        return cell
    }
    

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let videoURL = videoURLs[indexPath.row]
        if let videoPlayerVC = storyboard?.instantiateViewController(withIdentifier: "VideoPlayerViewController") as? VideoPlayerViewController {
            videoPlayerVC.videoURL = videoURL
            self.navigationController?.pushViewController(videoPlayerVC, animated: true)
        }
    }

    func generateThumbnail(for videoURL: URL) -> UIImage? {
        let asset = AVAsset(url: videoURL)
        let assetImgGenerate = AVAssetImageGenerator(asset: asset)
        assetImgGenerate.appliesPreferredTrackTransform = true
        let time = CMTimeMakeWithSeconds(1.0, preferredTimescale: 600)
        do {
            let img = try assetImgGenerate.copyCGImage(at: time, actualTime: nil)
            let thumbnail = UIImage(cgImage: img)
            return thumbnail
        } catch {
            print("Error generating thumbnail for \(videoURL.lastPathComponent): \(error.localizedDescription)")
            return nil
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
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

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
    }
}

import UIKit
import AVFoundation
import AVKit


class VideoCollectionViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    private var appDelegate: AppDelegate {
            return UIApplication.shared.delegate as! AppDelegate
        }
    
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
        videoURLs1 = videoURLs
    }


    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return videoURLs1.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "VideoCell", for: indexPath) as! VideoCollectionViewCell
            let videoURL = videoURLs1[indexPath.row]
            
            DispatchQueue.global().async {
                if let thumbnail = self.generateThumbnail(for: videoURL) {
                    DispatchQueue.main.async {
                        cell.imageView.image = thumbnail
                        self.appDelegate.btnImageView1 = thumbnail
                        
                        if indexPath.row == videoURLs1.count - 1 {
                            self.onThumbnailsLoaded?()
                            self.onThumbnailsLoaded = nil
                        }
                    }
                }
        }
        return cell
    }
    

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if let videoPlayerVC = storyboard?.instantiateViewController(withIdentifier: "VideoPlayerViewController") as? VideoPlayerViewController {
            videoPlayerVC.videoURLs = videoURLs1
            videoPlayerVC.selectedIndex = indexPath.row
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

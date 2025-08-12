import UIKit
import AVFoundation

// Define MediaType enum to distinguish between photos and videos
public enum MediaType {
    case photos
    case videos
}

class PhotoCollectionViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate {

    // MARK: - Global Variables (from AppDelegate)
    private var appDelegate: AppDelegate {
        return UIApplication.shared.delegate as! AppDelegate
    }

    // MARK: - Outlets
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var videosButton: UIButton!
    @IBOutlet weak var photosButton: UIButton!
    @IBOutlet weak var collectionView: UICollectionView!

    // MARK: - Properties
    var receivedImages: [UIImage] = []
    var receivedVideoURLs: [URL] = []
    let label = UILabel()

    public var currentMediaType: MediaType = .photos
    private var videoContentVC: VideoCollectionViewController?
    private var currentEmbeddedChildVC: UIViewController?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: containerView.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])

        navigationItem.setHidesBackButton(true, animated: true)
        
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.estimatedItemSize = .zero
        }
        
        videoContentVC = storyboard?.instantiateViewController(withIdentifier: "VideoCollectionViewController") as? VideoCollectionViewController
        
        // Initial data load from AppDelegate
        receivedImages = appDelegate.imgArr1
        receivedVideoURLs = appDelegate.recordedVideos1
        
        updateUIForMediaType(.photos)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // Reload data from AppDelegate every time the view appears to get the latest videos/images
        receivedImages = appDelegate.imgArr1
        receivedVideoURLs = appDelegate.recordedVideos1
        
        updateUIForMediaType(currentMediaType)
        
        currentEmbeddedChildVC?.beginAppearanceTransition(true, animated: animated)
        currentEmbeddedChildVC?.endAppearanceTransition()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        currentEmbeddedChildVC?.beginAppearanceTransition(false, animated: animated)
        currentEmbeddedChildVC?.endAppearanceTransition()
    }

    // MARK: - Actions
    @IBAction func photosButtonTapped(_ sender: UIButton) {
        currentMediaType = .photos
        updateUIForMediaType(currentMediaType)
        label.isHidden = true
    }

    @IBAction func videosButtonTapped(_ sender: UIButton) {
        currentMediaType = .videos
        updateUIForMediaType(currentMediaType)
        if let existingChild = currentEmbeddedChildVC {
            existingChild.willMove(toParent: nil)
            existingChild.view.removeFromSuperview()
            existingChild.removeFromParent()
            currentEmbeddedChildVC = nil
        }
        
        collectionView.isHidden = true
        
        // Fetch the latest videos from the app delegate
        receivedVideoURLs = appDelegate.recordedVideos1
        
        if receivedVideoURLs.isEmpty {
            label.isHidden = false
            label.text = "No video Recorded..!"
            label.textColor = .black
            label.textAlignment = .center
            label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
            label.numberOfLines = 0
            label.translatesAutoresizingMaskIntoConstraints = false
            
            containerView.addSubview(label)
            
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
                label.leadingAnchor.constraint(greaterThanOrEqualTo: containerView.leadingAnchor, constant: 20),
                label.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -20)
            ])
            
            return
        }

        guard let videoVC = videoContentVC else {
            print("Error: VideoCollectionViewController could not be instantiated.")
            return
        }
        
        // Pass the videos from the updated `receivedVideoURLs` to the child view controller
        videoVC.videoURLs = receivedVideoURLs

        addChild(videoVC)
        videoVC.view.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(videoVC.view)

        NSLayoutConstraint.activate([
            videoVC.view.topAnchor.constraint(equalTo: containerView.topAnchor),
            videoVC.view.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            videoVC.view.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            videoVC.view.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])

        videoVC.didMove(toParent: self)
        currentEmbeddedChildVC = videoVC
        
        // Ensure the video collection view reloads its data
        videoVC.collectionView.reloadData()
    }

    func updateUIForMediaType(_ type: MediaType) {
        photosButton.setTitleColor(type == .photos ? .blue : .gray, for: .normal)
        videosButton.setTitleColor(type == .videos ? .blue : .gray, for: .normal)

        label.isHidden = true

        if type == .photos {
            collectionView.isHidden = false
            if let existingChild = currentEmbeddedChildVC {
                existingChild.willMove(toParent: nil)
                existingChild.view.removeFromSuperview()
                existingChild.removeFromParent()
                currentEmbeddedChildVC = nil
            }
            collectionView.reloadData()
        } else {
            collectionView.isHidden = true
        }
    }

    // MARK: - UICollectionViewDataSource
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return receivedImages.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as? PhotoCollectionViewCell else {
            fatalError("Unable to dequeue PhotoCollectionViewCell with identifier 'PhotoCell'. Check registration and Custom Class.")
        }
        cell.imageView.image = receivedImages[indexPath.row]
        return cell
    }


    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let openPhoto = self.storyboard?.instantiateViewController(withIdentifier: "ImageOpenViewController") as? ImageOpenViewController else { return }
        openPhoto.selectedImage = receivedImages[indexPath.row]
        openPhoto.imageArr = receivedImages
        openPhoto.selectedIndex = indexPath.row
        self.navigationController?.pushViewController(openPhoto, animated: true)
    }

    @IBAction func btnCancel(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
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
        return UIEdgeInsets(top: 8, left: 15, bottom: 8, right: 15)
    }
}

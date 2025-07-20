import UIKit

class VideoCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var playIconImageView: UIImageView! // NEW: Connect this in your Storyboard/XIB

    override func awakeFromNib() {
        super.awakeFromNib()
        imageView.layer.cornerRadius = 15
        imageView.clipsToBounds = true

        // Configure the play icon (e.g., set an image like "play.circle.fill" from SF Symbols)
        playIconImageView.image = UIImage(systemName: "play.circle.fill")
        playIconImageView.tintColor = .white // Adjust color as needed
        playIconImageView.contentMode = .scaleAspectFit
        // Ensure the play icon is centered on the image view
        playIconImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            playIconImageView.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            playIconImageView.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            playIconImageView.widthAnchor.constraint(equalToConstant: 40), // Adjust size
            playIconImageView.heightAnchor.constraint(equalToConstant: 40)  // Adjust size
        ])
    }

    // You might want to override prepareForReuse to clear the image or hide the icon
    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        playIconImageView.image = UIImage(systemName: "play.circle.fill") // Reset icon
    }
}

import UIKit

class VideoCollectionViewCell: UICollectionViewCell {
    

    @IBOutlet weak var playIconImageView: UIImageView!
    @IBOutlet weak var imageView: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        imageView.layer.cornerRadius = 10
        imageView.clipsToBounds = true

        playIconImageView.image = UIImage(systemName: "play.circle.fill")
        playIconImageView.tintColor = .white
        playIconImageView.contentMode = .scaleAspectFit

        playIconImageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            playIconImageView.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            playIconImageView.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            playIconImageView.widthAnchor.constraint(equalToConstant: 110),
            playIconImageView.heightAnchor.constraint(equalToConstant: 110)
        ])
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        playIconImageView.image = UIImage(systemName: "play.circle.fill")
    }
}

import UIKit

class ThumbTextSlider: UISlider {
    
    private let thumbTextLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = .black
        label.backgroundColor = .clear
        label.adjustsFontSizeToFitWidth = true
        label.font = UIFont.boldSystemFont(ofSize: 14)
        label.layer.zPosition = 1
        return label
    }()
    
    private var thumbFrame: CGRect {
        return thumbRect(forBounds: bounds, trackRect: trackRect(forBounds: bounds), value: value)
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        
        addSubview(thumbTextLabel)
        setThumbImage(thumbImage(), for: .highlighted)
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        self.value = round(self.value)
        
        let frame = thumbFrame
        thumbTextLabel.frame = frame
        thumbTextLabel.text = "\(Int(self.value))"
    }

    private func thumbImage() -> UIImage {
        let width: CGFloat = 50
        let height: CGFloat = 50
        thumbView.frame = CGRect(x: 0, y: 0, width: width, height: height)
        thumbView.layer.cornerRadius = height / 2
        thumbView.backgroundColor = .systemRed

        let renderer = UIGraphicsImageRenderer(size: thumbView.bounds.size)
        return renderer.image { ctx in
            ctx.cgContext.setShadow(offset: .zero, blur: 5, color: UIColor.black.cgColor)
            thumbView.layer.render(in: ctx.cgContext)
        }
    }

    override func trackRect(forBounds bounds: CGRect) -> CGRect {
        return CGRect(origin: bounds.origin, size: CGSize(width: bounds.width, height: 5))
    }

    private lazy var thumbView: UIView = {
        let view = UIView()
        return view
    }()
}

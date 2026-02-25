import UIKit
import Kingfisher

class FilmCollectionViewCell: UICollectionViewCell {
    static let reuseCellId = "FilmId"

    override init(frame: CGRect) {
        super.init(frame: frame)
        stackView.addArrangedSubview(title)
        stackView.addArrangedSubview(imageView)
        stackView.addArrangedSubview(voteAverage)
        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            imageView.heightAnchor.constraint(equalToConstant: 240),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("Initalize with normal init")
    }

    lazy var stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fill
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        stackView.layer.shadowOffset = CGSize(width: 4, height: 4)
        stackView.layer.shadowRadius = 6
        stackView.backgroundColor = .black
        stackView.layer.shadowOpacity = 0.6
        stackView.layer.cornerRadius = 10
        stackView.spacing = 12
        return stackView
    }()

    lazy var imageView: UIImageView = {
        let image = UIImageView()
        image.translatesAutoresizingMaskIntoConstraints = false
        image.layer.cornerRadius = 10
        image.clipsToBounds = true
        image.contentMode = .scaleAspectFit
        return image
    }()

    lazy var title: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .white
        label.numberOfLines = 0
        return label
    }()

    lazy var voteAverage: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .white
        return label
    }()

    func configure(with film: Film) {
        imageView.kf.indicatorType = .activity
        let poster = film.createPosterUrl()
        if poster == "No image" {
            imageView.image = UIImage(systemName: "photo.trianglebadge.exclamationmark.fill")
        } else {
            imageView.kf
                .setImage(
                    with: URL(string: poster)
                )
        }

        title.text = film.title
        voteAverage.text = "Puntuation: \(film.voteAverage)"
    }

}

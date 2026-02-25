import UIKit
import Kingfisher

class FilmDetailViewController: UIViewController {
    let film: Film
    var isFavorite = false
    let viewModel = FilmViewModel()

    init(film: Film) {
        self.film = film
        super.init(nibName: nil, bundle: nil)
        isFilmFavorite()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
    }

    lazy var stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.distribution = .fillProportionally
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = UIEdgeInsets(top: 12, left: 8, bottom: 8, right: 8)
        stackView.spacing = 24
        return stackView
    }()

    lazy var imageView: UIImageView = {
        let image = UIImageView()
        image.translatesAutoresizingMaskIntoConstraints = false
        image.layer.cornerRadius = 10
        image.clipsToBounds = true
        image.layer.borderWidth = 1
        image.layer.borderColor = UIColor.darkGray.cgColor
        return image
    }()

    lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .title1)
        label.textColor = .black
        label.numberOfLines = 0
        return label
    }()

    lazy var overviewLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.textColor = .black
        label.numberOfLines = 0
        return label
    }()

    lazy var dateLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .black
        return label
    }()

    lazy var favoriteButton: UIButton = {
        let btn = UIButton()
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.setBackgroundImage(UIImage(systemName: isFavorite ? "star.fill" : "star"), for: .normal)
        btn.tintColor = .systemYellow
        return btn
    }()

    func configure() {
        view.addSubview(dateLabel)
        view.addSubview(stackView)
        view.addSubview(favoriteButton)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(imageView)
        stackView.addArrangedSubview(overviewLabel)

        favoriteButton.addTarget(self, action: #selector(toggleFavorite), for: .touchUpInside)

        titleLabel.text = film.title
        let backdrop = film.createBackdropUrl()
        if backdrop == "No image" {
            imageView.image = UIImage(systemName: "photo.trianglebadge.exclamationmark.fill")
            imageView.contentMode = .scaleAspectFit
            imageView.layer.borderWidth = 0
        } else {
            imageView.kf
                .setImage(
                    with: URL(string: backdrop)
                )
        }
        overviewLabel.text = film.overview.count > 0 ? film.overview : "There is no overview in this film, sorry for the inconvenience"
        dateLabel.text = "Release date: \(film.releaseDate)"

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            stackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 12),
            stackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -12),

            dateLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            dateLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            favoriteButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            favoriteButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            favoriteButton.widthAnchor.constraint(equalToConstant: 50),
            favoriteButton.heightAnchor.constraint(equalToConstant: 50),
        ])
    }

    @objc func toggleFavorite() {
        if isFavorite {
            viewModel.delFavFilm(film)
            FavoriteFilmsCollectionViewController().reloadFavoriteList()

        } else {
            viewModel.addFavFilm(film)
            FavoriteFilmsCollectionViewController().reloadFavoriteList()
        }
        isFavorite = !isFavorite
        favoriteButton
            .setBackgroundImage(
                UIImage(systemName: isFavorite ? "star.fill" : "star"),
                for: .normal
            )
    }

    private func isFilmFavorite() {
        let films = viewModel.loadFavFilms()
        if films.count > 0 {
            films.forEach { f in
                if f.id == self.film.id {
                    isFavorite = true
                    return
                }
            }
        }
    }
}

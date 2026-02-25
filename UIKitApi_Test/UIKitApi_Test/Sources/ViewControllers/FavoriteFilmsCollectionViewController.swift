import UIKit

class FavoriteFilmsCollectionViewController: UICollectionViewController {
    let filmVM = FilmViewModel()
    var films: [Film] = []

    init() {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 180, height: 320)
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 4, left: 8, bottom: 8, right: 8)
        super.init(collectionViewLayout: layout)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    lazy var noFavFilmsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.distribution = .fill
        stackView.alignment = .fill

        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "star.rectangle")
        imageView.tintColor = .black
        imageView.heightAnchor.constraint(equalToConstant: 120).isActive = true

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "You don't have any favorite movie currently, please add one"
        label.textColor = .black
        label.numberOfLines = 0
        label.font = UIFont.systemFont(ofSize: 16)

        stackView.addArrangedSubview(imageView)
        stackView.addArrangedSubview(label)

        stackView.isHidden = true

        return stackView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        collectionView
            .register(
                FilmCollectionViewCell.self,
                forCellWithReuseIdentifier: FilmCollectionViewCell
                    .reuseCellId)
        self.navigationController?.navigationBar.topItem?.title = "Favorite films"
        self.navigationController?.navigationBar.prefersLargeTitles = true

        view.addSubview(noFavFilmsStackView)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setup()
    }

    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return films.count
    }

    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let film = films[indexPath.row]
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: FilmCollectionViewCell.reuseCellId,
            for: indexPath
        ) as! FilmCollectionViewCell
        cell.layer.cornerRadius = 10
        cell.configure(with: film)
        return cell
    }

    override func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        navigationController?.present(
            FilmDetailViewController(film: films[indexPath.row]),
            animated: true
        )
    }

    private func setup() {
        reloadFavoriteList()
        noFavFilmsStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        noFavFilmsStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24).isActive = true
        noFavFilmsStackView.widthAnchor.constraint(equalToConstant: 140).isActive = true
    }

    func reloadFavoriteList() {
        films = filmVM.loadFavFilms()
        if films.isEmpty {
            noFavFilmsStackView.isHidden = false
        } else {
            noFavFilmsStackView.isHidden = true
        }
        collectionView.reloadData()
    }
}


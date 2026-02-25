import UIKit

class FilmViewController: UICollectionViewController {
    let filmVM = FilmViewModel()
    var films: [Film] = []
    var isWifiOn = true
    var page: String = "1"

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

    lazy var spinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        spinner.color = .black
        return spinner
    }()

    lazy var wifiErrorStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.distribution = .fill
        stackView.alignment = .fill

        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.image = UIImage(systemName: "wifi.exclamationmark")
        imageView.tintColor = .red
        imageView.heightAnchor.constraint(equalToConstant: 120).isActive = true

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Connection Error, restart your wifi and try again"
        label.textColor = .red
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
        view.addSubview(wifiErrorStackView)
        view.addSubview(spinner)
        collectionView.prefetchDataSource = self

        spinner.startAnimating()
        self.navigationController?.navigationBar.topItem?.title = "Popular Films"
        self.navigationController?.navigationBar.prefersLargeTitles = true
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "wifi.slash"),
            style: .plain,
            target: self,
            action: #selector(turnWifi)
        )

        getFilms()

        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            spinner.widthAnchor.constraint(equalToConstant: 120),
            spinner.heightAnchor.constraint(equalToConstant: 120),

            wifiErrorStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            wifiErrorStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            wifiErrorStackView.widthAnchor.constraint(equalToConstant: 140),

        ])
    }

    private func getFilms() {
        Task {
            do {
                films += try await filmVM.getPopularFilms(isWifiOn: self.isWifiOn, page: self.page).results
                collectionView.reloadData()
            } catch FilmError.invalidData {
                    print("Data not valid")
            } catch FilmError.invalidResponse {
                if isWifiOn {
                    print("Response not valid")
                } else {
                    wifiErrorStackView.isHidden = false
                }
            } catch {
                print("Unexpected Error")
            }
            spinner.stopAnimating()
        }
    }

    @objc func turnWifi() {
        isWifiOn.toggle()
        page = "1"
        print(isWifiOn)
        if isWifiOn {
            wifiErrorStackView.isHidden = true
            getFilms()
            collectionView.reloadData()
        } else {
            films.removeAll()
            getFilms()
            collectionView.reloadData()
        }
    }
}

extension FilmViewController: UICollectionViewDataSourcePrefetching {
    func collectionView(
        _ collectionView: UICollectionView,
        prefetchItemsAt indexPaths: [IndexPath]
    ) {
        if !filmVM.isLoading {
            spinner.startAnimating()
            let numPage = Int(page)! + 1
            page = "\(numPage)"
            print("Page: \(page)")
            Task {
                getFilms()
                spinner.stopAnimating()
            }
        }
    }
}


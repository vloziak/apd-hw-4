import UIKit

final class FavoritesViewController: UIViewController, UITableViewDataSource {

    private let favoritesStore: FavoritesStore

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let emptyLabel = UILabel()

    init(favoritesStore: FavoritesStore) {
        self.favoritesStore = favoritesStore
        super.init(nibName: nil, bundle: nil)
        title = "Favorites"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        setUpViews()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(favoritesDidChange),
            name: FavoritesStore.didChangeNotification,
            object: favoritesStore
        )
        reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    @objc private func favoritesDidChange() {
        reload()
    }

    private func reload() {
        let isEmpty = favoritesStore.cats.isEmpty
        emptyLabel.isHidden = !isEmpty
        tableView.isHidden = isEmpty
        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        favoritesStore.cats.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: FavoriteCell.reuseIdentifier,
            for: indexPath
        ) as! FavoriteCell
        let cat = favoritesStore.cats[indexPath.row]
        cell.configure(with: cat)
        cell.onRemove = { [weak self] in
            self?.favoritesStore.remove(id: cat.id)
        }
        return cell
    }

    private func setUpViews() {
        tableView.dataSource = self
        tableView.register(FavoriteCell.self, forCellReuseIdentifier: FavoriteCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 68
        tableView.allowsSelection = false
        tableView.accessibilityIdentifier = "favorites.list"

        emptyLabel.text = "No favorite cats yet.\nTap Favorite on the Discover tab to save one."
        emptyLabel.font = .preferredFont(forTextStyle: .body)
        emptyLabel.adjustsFontForContentSizeCategory = true
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.accessibilityIdentifier = "favorites.empty"

        tableView.translatesAutoresizingMaskIntoConstraints = false
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        view.addSubview(emptyLabel)

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            emptyLabel.centerYAnchor.constraint(equalTo: guide.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -32)
        ])
    }
}

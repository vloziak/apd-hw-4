import UIKit

final class DiscoveryViewController: UIViewController {

    enum State {
        case loading
        case loaded(Cat)
        case failed
    }

    private let service: CatService
    private let favoritesStore: FavoritesStore
    private let breedFilterStore: BreedFilterStore

    private var state: State = .loading {
        didSet { render() }
    }

    private var currentRequest: Task<Void, Never>?

    private var breedButtons: [BreedFilter: UIButton] = [:]
    private let breedSelectionLabel = UILabel()
    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let breedLabel = UILabel()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let errorLabel = UILabel()
    private let retryButton = UIButton(configuration: .filled())
    private let favoriteButton = UIButton(configuration: .tinted())
    private let nextButton = UIButton(configuration: .filled())

    init(service: CatService, favoritesStore: FavoritesStore, breedFilterStore: BreedFilterStore) {
        self.service = service
        self.favoritesStore = favoritesStore
        self.breedFilterStore = breedFilterStore
        super.init(nibName: nil, bundle: nil)
        title = "Discover"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setUpViews()
        setUpLayout()
        renderBreedSelection()
        render()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(favoritesDidChange),
            name: FavoritesStore.didChangeNotification,
            object: favoritesStore
        )

        requestCat()
    }

    private func requestCat() {
        guard currentRequest == nil else { return }
        let requestedFilter = breedFilterStore.selected
        state = .loading

        currentRequest = Task { [weak self] in
            guard let self else { return }
            let result: State
            do {
                let cat = try await service.nextCat(breedID: requestedFilter.breedID)
                result = .loaded(cat)
            } catch {
                result = .failed
            }
            currentRequest = nil

            if requestedFilter != breedFilterStore.selected {
                requestCat()
            } else {
                state = result
            }
        }
    }

    @objc private func nextTapped() {
        requestCat()
    }

    @objc private func retryTapped() {
        requestCat()
    }

    @objc private func favoriteTapped() {
        guard case .loaded(let cat) = state else { return }
        favoritesStore.add(cat)
    }

    @objc private func breedTapped(_ sender: UIButton) {
        guard let filter = breedButtons.first(where: { $0.value === sender })?.key else { return }
        breedFilterStore.select(filter)
        renderBreedSelection()
        requestCat()
    }

    @objc private func favoritesDidChange() {
        updateFavoriteButtonTitle()
    }

    private func render() {
        switch state {
        case .loading:
            loadingIndicator.isHidden = false
            loadingIndicator.startAnimating()
            imageView.isHidden = true
            nameLabel.isHidden = true
            breedLabel.isHidden = true
            errorLabel.isHidden = true
            retryButton.isHidden = true
            setCatButtons(available: false)

        case .loaded(let cat):
            loadingIndicator.stopAnimating()
            loadingIndicator.isHidden = true
            imageView.image = UIImage(systemName: cat.imageName)
            imageView.accessibilityLabel = "\(cat.breedName) cat"
            imageView.isHidden = false
            nameLabel.text = cat.id.capitalized
            nameLabel.accessibilityValue = cat.id
            nameLabel.isHidden = false
            breedLabel.text = cat.breedName
            breedLabel.isHidden = false
            errorLabel.isHidden = true
            retryButton.isHidden = true
            setCatButtons(available: true)

        case .failed:
            loadingIndicator.stopAnimating()
            loadingIndicator.isHidden = true
            imageView.isHidden = true
            nameLabel.isHidden = true
            breedLabel.isHidden = true
            errorLabel.isHidden = false
            retryButton.isHidden = false
            setCatButtons(available: false)
        }
        updateFavoriteButtonTitle()
    }

    private func setCatButtons(available: Bool) {
        nextButton.isEnabled = available
        favoriteButton.isEnabled = available
        nextButton.isHidden = !available
        favoriteButton.isHidden = !available
    }

    private func updateFavoriteButtonTitle() {
        let isSaved: Bool
        if case .loaded(let cat) = state {
            isSaved = favoritesStore.contains(id: cat.id)
        } else {
            isSaved = false
        }
        favoriteButton.configuration?.title = isSaved ? "Saved" : "Favorite"
        favoriteButton.configuration?.image = UIImage(systemName: isSaved ? "heart.fill" : "heart")
    }

    private func renderBreedSelection() {
        let selected = breedFilterStore.selected
        for (filter, button) in breedButtons {
            let isSelected = filter == selected
            var configuration: UIButton.Configuration = isSelected ? .filled() : .gray()
            configuration.title = filter.title
            configuration.cornerStyle = .capsule
            button.configuration = configuration
            button.accessibilityTraits = isSelected ? [.button, .selected] : .button
        }
        breedSelectionLabel.text = "Showing: \(selected.title)"
        breedSelectionLabel.accessibilityValue = selected.rawValue
    }

    private func setUpViews() {
        for filter in BreedFilter.allCases {
            let button = UIButton(configuration: .gray())
            button.accessibilityIdentifier = "breed.\(filter.rawValue)"
            button.addTarget(self, action: #selector(breedTapped(_:)), for: .touchUpInside)
            breedButtons[filter] = button
        }

        breedSelectionLabel.font = .preferredFont(forTextStyle: .footnote)
        breedSelectionLabel.adjustsFontForContentSizeCategory = true
        breedSelectionLabel.textColor = .secondaryLabel
        breedSelectionLabel.textAlignment = .center
        breedSelectionLabel.accessibilityIdentifier = "breed.selection"

        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemOrange
        imageView.isAccessibilityElement = true
        imageView.accessibilityTraits = .image
        imageView.accessibilityIdentifier = "cat.image"

        nameLabel.font = .preferredFont(forTextStyle: .largeTitle)
        nameLabel.adjustsFontForContentSizeCategory = true
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 0
        nameLabel.accessibilityIdentifier = "cat.name"

        breedLabel.font = .preferredFont(forTextStyle: .title3)
        breedLabel.adjustsFontForContentSizeCategory = true
        breedLabel.textColor = .secondaryLabel
        breedLabel.textAlignment = .center
        breedLabel.numberOfLines = 0

        loadingIndicator.hidesWhenStopped = false
        loadingIndicator.isAccessibilityElement = true
        loadingIndicator.accessibilityLabel = "Loading a cat"
        loadingIndicator.accessibilityIdentifier = "cat.loading"

        errorLabel.text = "Could not load a cat. Please try again."
        errorLabel.font = .preferredFont(forTextStyle: .body)
        errorLabel.adjustsFontForContentSizeCategory = true
        errorLabel.textColor = .systemRed
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        errorLabel.accessibilityIdentifier = "cat.error"

        retryButton.configuration?.title = "Retry"
        retryButton.configuration?.image = UIImage(systemName: "arrow.clockwise")
        retryButton.configuration?.imagePadding = 6
        retryButton.accessibilityIdentifier = "cat.retry"
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)

        favoriteButton.configuration?.imagePadding = 6
        favoriteButton.accessibilityIdentifier = "cat.favorite"
        favoriteButton.addTarget(self, action: #selector(favoriteTapped), for: .touchUpInside)

        nextButton.configuration?.title = "Next"
        nextButton.configuration?.image = UIImage(systemName: "arrow.right")
        nextButton.configuration?.imagePlacement = .trailing
        nextButton.configuration?.imagePadding = 6
        nextButton.accessibilityIdentifier = "cat.next"
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
    }

    private func setUpLayout() {
        let breedStack = UIStackView(arrangedSubviews: BreedFilter.allCases.compactMap { breedButtons[$0] })
        breedStack.axis = .horizontal
        breedStack.spacing = 8
        breedStack.distribution = .fillEqually

        let filterStack = UIStackView(arrangedSubviews: [breedStack, breedSelectionLabel])
        filterStack.axis = .vertical
        filterStack.spacing = 6

        let contentStack = UIStackView(arrangedSubviews: [
            loadingIndicator, imageView, nameLabel, breedLabel, errorLabel, retryButton
        ])
        contentStack.axis = .vertical
        contentStack.alignment = .center
        contentStack.spacing = 12

        let buttonStack = UIStackView(arrangedSubviews: [favoriteButton, nextButton])
        buttonStack.axis = .horizontal
        buttonStack.spacing = 16
        buttonStack.distribution = .fillEqually

        for subview in [filterStack, contentStack, buttonStack] {
            subview.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(subview)
        }
        imageView.translatesAutoresizingMaskIntoConstraints = false

        let guide = view.safeAreaLayoutGuide
        let centerContent = contentStack.centerYAnchor.constraint(equalTo: guide.centerYAnchor)
        centerContent.priority = .defaultHigh
        NSLayoutConstraint.activate([
            centerContent,
            filterStack.topAnchor.constraint(equalTo: guide.topAnchor, constant: 12),
            filterStack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
            filterStack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24),

            imageView.widthAnchor.constraint(equalToConstant: 160),
            imageView.heightAnchor.constraint(equalToConstant: 160),

            contentStack.topAnchor.constraint(greaterThanOrEqualTo: filterStack.bottomAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24),

            buttonStack.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 24),
            buttonStack.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -24),
            buttonStack.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -16),
            buttonStack.topAnchor.constraint(greaterThanOrEqualTo: contentStack.bottomAnchor, constant: 16),
            buttonStack.heightAnchor.constraint(greaterThanOrEqualToConstant: 50)
        ])
    }
}

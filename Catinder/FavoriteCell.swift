import UIKit

final class FavoriteCell: UITableViewCell {
    static let reuseIdentifier = "FavoriteCell"

    var onRemove: (() -> Void)?

    private let catImageView = UIImageView()
    private let nameLabel = UILabel()
    private let breedLabel = UILabel()
    private let removeButton = UIButton(configuration: .plain())

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        setUpViews()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onRemove = nil
    }

    func configure(with cat: Cat) {
        let displayName = cat.id.capitalized
        catImageView.image = UIImage(systemName: cat.imageName)
        nameLabel.text = displayName
        breedLabel.text = cat.breedName

        accessibilityIdentifier = "favorite.\(cat.id)"
        accessibilityValue = cat.id

        removeButton.accessibilityIdentifier = "favorite.remove.\(cat.id)"
        removeButton.accessibilityLabel = "Remove \(displayName)"
    }

    @objc private func removeTapped() {
        onRemove?()
    }

    private func setUpViews() {
        catImageView.contentMode = .scaleAspectFit
        catImageView.tintColor = .systemOrange
        catImageView.isAccessibilityElement = false

        nameLabel.font = .preferredFont(forTextStyle: .headline)
        nameLabel.adjustsFontForContentSizeCategory = true
        nameLabel.numberOfLines = 0

        breedLabel.font = .preferredFont(forTextStyle: .subheadline)
        breedLabel.adjustsFontForContentSizeCategory = true
        breedLabel.textColor = .secondaryLabel
        breedLabel.numberOfLines = 0

        removeButton.configuration?.image = UIImage(systemName: "trash")
        removeButton.configuration?.baseForegroundColor = .systemRed
        removeButton.addTarget(self, action: #selector(removeTapped), for: .touchUpInside)

        let textStack = UIStackView(arrangedSubviews: [nameLabel, breedLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        let rowStack = UIStackView(arrangedSubviews: [catImageView, textStack, removeButton])
        rowStack.axis = .horizontal
        rowStack.alignment = .center
        rowStack.spacing = 12

        rowStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(rowStack)

        let margins = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            catImageView.widthAnchor.constraint(equalToConstant: 44),
            catImageView.heightAnchor.constraint(equalToConstant: 44),
            removeButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 44),
            removeButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),

            rowStack.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            rowStack.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            rowStack.topAnchor.constraint(equalTo: margins.topAnchor),
            rowStack.bottomAnchor.constraint(equalTo: margins.bottomAnchor)
        ])
        removeButton.setContentHuggingPriority(.required, for: .horizontal)
        removeButton.setContentCompressionResistancePriority(.required, for: .horizontal)
    }
}

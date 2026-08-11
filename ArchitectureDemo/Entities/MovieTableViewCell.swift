import UIKit

// MARK: - 通用组件：电影列表 Cell
final class MovieTableViewCell: UITableViewCell {
    static let reuseIdentifier = "MovieTableViewCell"

    // MARK: - UI Elements
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let yearLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let summaryLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        accessoryType = .disclosureIndicator

        contentView.addSubview(titleLabel)
        contentView.addSubview(yearLabel)
        contentView.addSubview(ratingLabel)
        contentView.addSubview(summaryLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: yearLabel.leadingAnchor, constant: -8),

            yearLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            yearLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            yearLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 40),

            ratingLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            ratingLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            ratingLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            summaryLabel.topAnchor.constraint(equalTo: ratingLabel.bottomAnchor, constant: 4),
            summaryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            summaryLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            summaryLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
        ])
    }

    // MARK: - Configuration
    func configure(with movie: Movie) {
        titleLabel.text = movie.title
        yearLabel.text = "\(movie.year)"
        ratingLabel.text = String(format: "⭐️ %.1f", movie.rating)
        ratingLabel.textColor = ratingColor(for: movie.rating)
        summaryLabel.text = movie.summary
    }

    /// 用 MoviePresentation 配置（Presenter/VIPER 阶段使用）
    func configure(with presentation: MoviePresentation) {
        titleLabel.text = presentation.displayTitle
        yearLabel.text = "" // displayTitle 已包含年份
        ratingLabel.text = presentation.ratingText
        ratingLabel.textColor = presentationRatingColor(for: presentation.ratingLevel)
        summaryLabel.text = presentation.summaryPreview
    }

    private func ratingColor(for rating: Double) -> UIColor {
        switch rating {
        case 9.0...: return .systemOrange
        case 7.0..<9.0: return .systemGreen
        default: return .systemGray
        }
    }

    private func presentationRatingColor(for level: MoviePresentation.RatingLevel) -> UIColor {
        switch level {
        case .high: return .systemOrange
        case .medium: return .systemGreen
        case .low: return .systemGray
        }
    }
}

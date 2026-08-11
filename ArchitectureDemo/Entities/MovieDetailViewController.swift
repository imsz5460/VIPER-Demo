import UIKit

// MARK: - 通用组件：电影详情页
final class MovieDetailViewController: UIViewController {

    private let movie: Movie

    // MARK: - UI Elements
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let posterGradientView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let posterIconView: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "film"))
        iv.tintColor = .white.withAlphaComponent(0.6)
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let metaStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let yearInfoLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let ratingInfoLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let dividerView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let summaryTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "剧情简介"
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let summaryLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Init
    init(movie: Movie) {
        self.movie = movie
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 设置渐变背景
        setupGradient()
    }

    private func setupGradient() {
        posterGradientView.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor.systemBlue.withAlphaComponent(0.3).cgColor,
            UIColor.systemPurple.withAlphaComponent(0.3).cgColor,
        ]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.frame = posterGradientView.bounds
        posterGradientView.layer.insertSublayer(gradient, at: 0)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        // 导航栏
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "关闭", style: .done, target: self, action: #selector(dismissSelf)
        )

        // 布局
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        // Poster
        posterGradientView.addSubview(posterIconView)
        contentStack.addArrangedSubview(posterGradientView)

        // 内边距容器
        let paddingView = UIView()
        paddingView.translatesAutoresizingMaskIntoConstraints = false
        let paddingStack = UIStackView()
        paddingStack.axis = .vertical
        paddingStack.spacing = 8
        paddingStack.translatesAutoresizingMaskIntoConstraints = false
        paddingView.addSubview(paddingStack)

        paddingStack.addArrangedSubview(titleLabel)
        paddingStack.addArrangedSubview(metaStack)
        paddingStack.addArrangedSubview(dividerView)
        paddingStack.addArrangedSubview(summaryTitleLabel)
        paddingStack.addArrangedSubview(summaryLabel)

        metaStack.addArrangedSubview(yearInfoLabel)
        metaStack.addArrangedSubview(ratingInfoLabel)

        contentStack.addArrangedSubview(paddingView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            posterGradientView.heightAnchor.constraint(equalToConstant: 250),

            posterIconView.centerXAnchor.constraint(equalTo: posterGradientView.centerXAnchor),
            posterIconView.centerYAnchor.constraint(equalTo: posterGradientView.centerYAnchor),
            posterIconView.widthAnchor.constraint(equalToConstant: 80),
            posterIconView.heightAnchor.constraint(equalToConstant: 80),

            paddingStack.topAnchor.constraint(equalTo: paddingView.topAnchor, constant: 20),
            paddingStack.leadingAnchor.constraint(equalTo: paddingView.leadingAnchor, constant: 20),
            paddingStack.trailingAnchor.constraint(equalTo: paddingView.trailingAnchor, constant: -20),
            paddingStack.bottomAnchor.constraint(equalTo: paddingView.bottomAnchor, constant: -20),

            dividerView.heightAnchor.constraint(equalToConstant: 0.5),
        ])

        // summary title 与上一个元素间距
        contentStack.setCustomSpacing(8, after: dividerView)
    }

    private func configureData() {
        titleLabel.text = movie.title
        yearInfoLabel.text = "📅 \(movie.year)"
        ratingInfoLabel.text = String(format: "⭐️ %.1f", movie.rating)
        ratingInfoLabel.textColor = .systemOrange
        summaryLabel.text = movie.summary
    }

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }
}

import UIKit

// MARK: - Router 协议
protocol MovieListRouter {
    func showDetailView(for movie: Movie)
}

// MARK: - Router 具体实现：旧版 UI
final class MovieListRouterImpl: MovieListRouter {

    /// Router 持有当前 ViewController 的弱引用，用于 push/present 操作
    private weak var sourceViewController: UIViewController?

    init(sourceViewController: UIViewController) {
        self.sourceViewController = sourceViewController
    }

    func showDetailView(for movie: Movie) {
        let detailVC = MovieDetailViewController(movie: movie)
        let nav = UINavigationController(rootViewController: detailVC)
        sourceViewController?.present(nav, animated: true)
    }
}

// MARK: - Router V2：新版 UI（演示 A/B 测试切换）
final class MovieListRouterV2: MovieListRouter {

    private weak var sourceViewController: UIViewController?

    init(sourceViewController: UIViewController) {
        self.sourceViewController = sourceViewController
    }

    func showDetailView(for movie: Movie) {
        let detailVC = MovieDetailViewControllerV2(movie: movie)
        let nav = UINavigationController(rootViewController: detailVC)
        sourceViewController?.present(nav, animated: true)
    }
}

// MARK: - 新版详情页（仅演示 Router 切换效果）
final class MovieDetailViewControllerV2: UIViewController {

    private let movie: Movie

    init(movie: Movie) {
        self.movie = movie
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "关闭", style: .done, target: self, action: #selector(dismissSelf)
        )

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        let gradientView = UIView()
        gradientView.translatesAutoresizingMaskIntoConstraints = false

        let titleLabel = UILabel()
        titleLabel.text = movie.title
        titleLabel.font = .systemFont(ofSize: 32, weight: .heavy)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let metaLabel = UILabel()
        metaLabel.text = "📅 \(movie.year)   ⭐️ \(String(format: "%.1f", movie.rating))"
        metaLabel.textColor = .white.withAlphaComponent(0.8)
        metaLabel.font = .systemFont(ofSize: 15)
        metaLabel.translatesAutoresizingMaskIntoConstraints = false

        gradientView.addSubview(titleLabel)
        gradientView.addSubview(metaLabel)

        let summaryLabel = UILabel()
        summaryLabel.text = movie.summary
        summaryLabel.font = .systemFont(ofSize: 15)
        summaryLabel.textColor = .secondaryLabel
        summaryLabel.numberOfLines = 0
        summaryLabel.translatesAutoresizingMaskIntoConstraints = false

        let badge = UILabel()
        badge.text = "🎨 V2 新版 UI"
        badge.font = .systemFont(ofSize: 12, weight: .medium)
        badge.textColor = .white
        badge.backgroundColor = .systemPink
        badge.textAlignment = .center
        badge.layer.cornerRadius = 10
        badge.clipsToBounds = true
        badge.translatesAutoresizingMaskIntoConstraints = false

        let contentStack = UIStackView(arrangedSubviews: [gradientView, summaryLabel, badge])
        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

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

            gradientView.heightAnchor.constraint(equalToConstant: 250),

            titleLabel.leadingAnchor.constraint(equalTo: gradientView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: gradientView.trailingAnchor, constant: -24),
            titleLabel.bottomAnchor.constraint(equalTo: metaLabel.topAnchor, constant: -8),

            metaLabel.leadingAnchor.constraint(equalTo: gradientView.leadingAnchor, constant: 24),
            metaLabel.bottomAnchor.constraint(equalTo: gradientView.bottomAnchor, constant: -24),

            summaryLabel.leadingAnchor.constraint(equalTo: contentStack.leadingAnchor, constant: 20),
            summaryLabel.trailingAnchor.constraint(equalTo: contentStack.trailingAnchor, constant: -20),

            badge.centerXAnchor.constraint(equalTo: contentStack.centerXAnchor),
            badge.widthAnchor.constraint(equalToConstant: 120),
            badge.heightAnchor.constraint(equalToConstant: 28),
        ])
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 设置渐变背景
        if let gradientView = (view.subviews.first(where: { $0 is UIScrollView })?.subviews
            .first(where: { $0 is UIStackView }) as? UIStackView)?.arrangedSubviews.first {
            gradientView.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
            let gradient = CAGradientLayer()
            gradient.colors = [UIColor.systemIndigo.cgColor, UIColor.systemPurple.cgColor, UIColor.systemPink.cgColor]
            gradient.startPoint = CGPoint(x: 0, y: 0)
            gradient.endPoint = CGPoint(x: 1, y: 1)
            gradient.frame = gradientView.bounds
            gradientView.layer.insertSublayer(gradient, at: 0)
        }
    }

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }
}

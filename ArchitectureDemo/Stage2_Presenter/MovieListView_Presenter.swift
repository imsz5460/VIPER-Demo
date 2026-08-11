import UIKit

// MARK: - 阶段二：引入 Presenter 的 View（UIKit 实现）

/// View 不再直接持有 ViewModel，而是通过 Presenter 获取展示数据。
/// 数据流：View → presenter.reload() → presenter 调 viewModel.fetchMovies()
///           → viewModel 通知 delegate(presenter) → presenter 转化数据 → 通知 delegate(view)

final class MovieListViewController_Presenter: UIViewController, MovieListPresenterDelegate {

    // MARK: - MovieListView 协议
    private let presenter: MovieListPresenter

    // MARK: - UI
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.register(MovieTableViewCell.self, forCellReuseIdentifier: MovieTableViewCell.reuseIdentifier)
        tv.dataSource = self
        tv.delegate = self
        tv.rowHeight = UITableView.automaticDimension
        tv.estimatedRowHeight = 100
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private var moviePresentations: [MoviePresentation] = []

    // MARK: - Init
    init(presenter: MovieListPresenter = MovieListPresenterImpl()) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        // View 把自己作为 Presenter 的 delegate
        bindPresenter()
    }

    private func setupUI() {
        title = "🎬 Top Movies (Presenter)"
        view.backgroundColor = .systemBackground

        let reloadButton = UIBarButtonItem(
            image: UIImage(systemName: "arrow.clockwise"),
            style: .plain,
            target: self,
            action: #selector(handleReloadTap)
        )
        navigationItem.rightBarButtonItem = reloadButton

        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    private func bindPresenter() {
        // Presenter 的 viewModelDidUpdate 触发后，Presenter 会转化数据
        // 并通过此回调通知 View
        if let impl = presenter as? MovieListPresenterImpl {
            impl._onUpdate = { [weak self] presentations in
                self?.updateWithMoviePresentations(presentations)
            }
        }
    }

    // MARK: - MovieListView 协议方法

    func didTapOnReload() {
        presenter.reload()
    }

    func didTapOnMovie(at index: Int) {
        let movie = presenter.viewModel.movies[index]
        showDetailView(for: movie)
    }

    func showDetailView(for movie: Movie) {
        let detailVC = MovieDetailViewController(movie: movie)
        let nav = UINavigationController(rootViewController: detailVC)
        present(nav, animated: true)
    }

    // MARK: - MovieListPresenterDelegate
    func updateWithMoviePresentations(_ movies: [MoviePresentation]) {
        self.moviePresentations = movies
        tableView.reloadData()
    }

    // MARK: - Actions
    @objc private func handleReloadTap() {
        didTapOnReload()
    }
}

// MARK: - UITableViewDataSource
extension MovieListViewController_Presenter: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        moviePresentations.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: MovieTableViewCell.reuseIdentifier, for: indexPath
        ) as? MovieTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(with: moviePresentations[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate
extension MovieListViewController_Presenter: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        didTapOnMovie(at: indexPath.row)
    }
}

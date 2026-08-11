import UIKit

// MARK: - 阶段一：MVVM View（UIKit 实现）

/// View 把自己作为 viewModel 的 delegate。
/// 数据流：用户点击 → View 调 viewModel.fetchMovies() → ViewModel 通知 delegate → updateWithMovies → 显示列表

final class MovieListViewController_MVVM: UIViewController, MovieListViewModelDelegate {

    // MARK: - MovieListView（博文协议要求）
    private let viewModel: MovieListViewModel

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

    // MARK: - Init
    init(viewModel: MovieListViewModel = MovieListViewModelImpl()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        // View 把自己作为 view model 的 delegate
        viewModel.delegate = self
    }

    private func setupUI() {
        title = "🎬 Top Movies (MVVM)"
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

    // MARK: - MovieListView 协议方法

    func updateWithMovies(_ movies: [Movie]) {
        // 将电影对象转化为展示用的数据显示到列表上
        // 在 MVVM 阶段，转化逻辑直接在 View 中
        tableView.reloadData()
    }

    func didTapOnReload() {
        viewModel.fetchMovies()
    }

    func didTapOnMovie(at index: Int) {
        let movie = viewModel.movies[index]
        showDetailView(for: movie)
    }

    func showDetailView(for movie: Movie) {
        let detailVC = MovieDetailViewController(movie: movie)
        let nav = UINavigationController(rootViewController: detailVC)
        present(nav, animated: true)
    }

    // MARK: - MovieListViewModelDelegate
    func viewModelDidUpdate(_ model: MovieListViewModel) {
        updateWithMovies(model.movies)
    }

    // MARK: - Actions
    @objc private func handleReloadTap() {
        didTapOnReload()
    }
}

// MARK: - UITableViewDataSource
extension MovieListViewController_MVVM: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.movies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: MovieTableViewCell.reuseIdentifier, for: indexPath
        ) as? MovieTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(with: viewModel.movies[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate
extension MovieListViewController_MVVM: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        didTapOnMovie(at: indexPath.row)
    }
}

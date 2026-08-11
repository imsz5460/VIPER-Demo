import UIKit


// MARK: - VIPER Presenter 协议（博文最终版，增加 router）
protocol VIPERMovieListPresenter: AnyObject, MovieListViewModelDelegate {
    func reload()
    func presentation(from movie: Movie) -> MoviePresentation
    func didTapOnMovie(at index: Int)
}

// MARK: - VIPER Presenter 具体实现
final class VIPERMovieListPresenterImpl: VIPERMovieListPresenter {

    private let viewModel: MovieListViewModel
    private let router: MovieListRouter

    // 通过闭包通知 View 更新，直接传递转化好的展示数据
    var _onUpdate: (([MoviePresentation]) -> Void)?

    // 缓存原始 Movie 数据，供点击时使用
    private var movies: [Movie] = []

    init(viewModel: MovieListViewModel = MovieListViewModelImpl(),
         router: MovieListRouter) {
        self.viewModel = viewModel
        self.router = router
        // Presenter 把自己作为 viewModel 的 delegate
        viewModel.delegate = self
    }

    func reload() {
        viewModel.fetchMovies()
    }

    func presentation(from movie: Movie) -> MoviePresentation {
        MoviePresentation(from: movie)
    }

    func didTapOnMovie(at index: Int) {
        guard index < movies.count else { return }
        let movie = movies[index]
        // Presenter 通过 Router 实现导航
        router.showDetailView(for: movie)
    }

    // MARK: - MovieListViewModelDelegate
    func viewModelDidUpdate(_ model: MovieListViewModel) {
        movies = model.movies
        let presentations = movies.map { presentation(from: $0) }
        _onUpdate?(presentations)
    }
}

// MARK: - VIPER ViewController
final class MovieListViewController_VIPER: UIViewController, MovieListPresenterDelegate {

    // MARK: - MovieListView 协议
    private let presenter: VIPERMovieListPresenter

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
    /// 通过 router 参数实现 A/B 测试：传入 MovieListRouterImpl 或 MovieListRouterV2
    init(router: MovieListRouter) {
        let vm = MovieListViewModelImpl()
        let p = VIPERMovieListPresenterImpl(viewModel: vm, router: router)
        self.presenter = p
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindPresenter()
    }

    private func setupUI() {
        title = "🎬 Top Movies (VIPER)"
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
        guard let impl = presenter as? VIPERMovieListPresenterImpl else { return }
        impl._onUpdate = { [weak self] presentations in
            self?.updateWithMoviePresentations(presentations)
        }
    }

    // MARK: - MovieListView 协议方法
    func didTapOnReload() {
        presenter.reload()
    }

    func didTapOnMovie(at index: Int) {
        // 用户行为交给 Presenter，Presenter 决定调用 Router 导航
        presenter.didTapOnMovie(at: index)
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
extension MovieListViewController_VIPER: UITableViewDataSource {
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
extension MovieListViewController_VIPER: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        didTapOnMovie(at: indexPath.row)
    }
}

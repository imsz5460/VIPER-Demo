import Foundation

// MARK: - 协议定义

protocol MovieListPresenterDelegate: AnyObject {
    func updateWithMoviePresentations(_ movies: [MoviePresentation])
}

protocol MovieListPresenter: AnyObject, MovieListViewModelDelegate {
    var viewModel: MovieListViewModel { get }
    func reload()
    func presentation(from movie: Movie) -> MoviePresentation
}

// MARK: - 具体实现

final class MovieListPresenterImpl: MovieListPresenter {
    let viewModel: MovieListViewModel

    init(viewModel: MovieListViewModel = MovieListViewModelImpl()) {
        self.viewModel = viewModel
        // Presenter 把自己作为 view model 的 delegate
        viewModel.delegate = self
    }

    // MARK: - MovieListPresenter
    func reload() {
        viewModel.fetchMovies()
    }

    func presentation(from movie: Movie) -> MoviePresentation {
        MoviePresentation(from: movie)
    }

    // MARK: - MovieListViewModelDelegate
    func viewModelDidUpdate(_ model: MovieListViewModel) {
        // 调用 updateWithMoviePresentations 并通知 delegate(view)
        // 通过闭包方式通知 View，直接传递转化好的展示数据
        let presentations = model.movies.map { presentation(from: $0) }
        _onUpdate?(presentations)
    }

    // 补充：View 通过此闭包接收更新通知
    var _onUpdate: (([MoviePresentation]) -> Void)?
}

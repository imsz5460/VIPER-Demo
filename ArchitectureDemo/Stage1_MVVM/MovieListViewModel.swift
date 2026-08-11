import Foundation

// MARK: - 协议定义

protocol MovieListViewModelDelegate: AnyObject {
    func viewModelDidUpdate(_ model: MovieListViewModel)
}

protocol MovieListViewModel: AnyObject {
    var delegate: MovieListViewModelDelegate? { get set }
    var movies: [Movie] { get }
    func fetchMovies()
}

// MARK: - 具体实现

final class MovieListViewModelImpl: MovieListViewModel {
    weak var delegate: MovieListViewModelDelegate?
    private(set) var movies: [Movie] = []

    private let service: MovieService

    init(service: MovieService = MovieService()) {
        self.service = service
    }

    func fetchMovies() {
        service.fetchMovies { [weak self] movies in
            guard let self = self else { return }
            self.movies = movies
            self.delegate?.viewModelDidUpdate(self)
        }
    }
}

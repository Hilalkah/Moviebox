//
//  MovieListViewModel.swift
//  Moviebox
//
//  Created by Hilal Kahraman on 4.02.2026.
//

import Foundation
import Combine

final class MovieListViewModel: MovieListViewModelProtocol {
    
    weak var delegate: MovieListViewModelDelegate?
    private let service: NetworkManagerProtocol
    private var movies: [Movie] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    init(service: NetworkManagerProtocol) {
        self.service = service
    }
    
    func load() {
        notify(.updateTitle("Movies"))
        notify(.setLoading(true))
                
        let movieRequest = TopMoviesRequestModel()
        
        service.fetch(with: movieRequest)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                
                self.notify(.setLoading(false))
                
                if case .failure(let error) = completion {
                    print(error)
                }
                
            } receiveValue: { [weak self] response in
                guard let self else { return }
                
                self.movies = response.results
                let presentations = response.results.map({ MoviePresentation(movie: $0)})
                self.notify(.showMovieList(presentations))
            }
            .store(in: &cancellables)

    }
    
    func selectMovie(at index: Int) {
        guard movies.indices.contains(index) else { return }
        let movie = movies[index]
        let viewModel = MovieDetailViewModel(movie: movie)
        delegate?.navigate(to: .detail(viewModel))
    }
    
    private func notify(_ output: MovieListViewModelOutput) {
        delegate?.handleViewModelOutput(output)
    }
}

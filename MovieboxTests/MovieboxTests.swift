//
//  MovieboxTests.swift
//  MovieboxTests
//
//  Created by Hilal Kahraman on 4.02.2026.
//

import XCTest
@testable import Moviebox

@MainActor
final class MovieboxTests: XCTestCase {
    
    private var view: MockView!
    private var viewModel: MovieListViewModel!
    private var service: MockTopMoviesService!

    override func setUp() {
        super.setUp()
        
        service = MockTopMoviesService()
        viewModel = MovieListViewModel(service: service)
        view = MockView()
        viewModel.delegate = view
    }

    func testExample() throws {
        // Given:
        let movie1 = try ResourceLoader.loadMovie(resource: .movie1)
        let movie2 = try ResourceLoader.loadMovie(resource: .movie2)
        service.movies = [movie1, movie2]
        
        let expectation = XCTestExpectation(
            description: "Movies loaded"
        )

        view.onMovieListShown = {
            expectation.fulfill()
        }

        // When:
        viewModel.load()
        
        wait(for: [expectation], timeout: 1)
                
        // Then:
        XCTAssertEqual(view.outputs.count, 4)
        
        switch try view.outputs.element(at: 0) {
        case .updateTitle(_):
            break // Success
        default:
            XCTFail("Fist output should be updateTitle")
        }
        
        XCTAssertEqual(try view.outputs.element(at: 1), .setLoading(true))
        
        let expectedMovies = [movie1, movie2].map({ MoviePresentation(movie: $0)})
        XCTAssertEqual(try view.outputs.element(at: 2), .showMovieList(expectedMovies))
        
        XCTAssertEqual(try view.outputs.element(at: 3), .setLoading(false))
    }
    
    func testNavigation() throws {
        // Given:
        let movie1 = try ResourceLoader.loadMovie(resource: .movie1)
        let movie2 = try ResourceLoader.loadMovie(resource: .movie2)
        service.movies = [movie1, movie2]
        
        let expectation = XCTestExpectation(
            description: "Movies loaded"
        )

        view.onMovieListShown = {
            expectation.fulfill()
        }
        
        viewModel.load()
        
        wait(for: [expectation], timeout: 1)
        
        view.reset()
        
        // When:
        viewModel.selectMovie(at: 0)
        
        // Then:
        XCTAssertTrue(view.detailRouteCalled)
    }
}

private class MockView: MovieListViewModelDelegate {
    
    var outputs: [MovieListViewModelOutput] = []
    var detailRouteCalled = false
    var onMovieListShown: (() -> Void)?
    
    func reset() {
        outputs.removeAll()
        detailRouteCalled = false
    }
    
    func handleViewModelOutput(_ output: MovieListViewModelOutput) {
        outputs.append(output)
        
        if case .showMovieList = output {
            onMovieListShown?()
        }
    }
    
    func navigate(to route: MovieListViewRoute) {
        switch route {
        case .detail:
            detailRouteCalled = true
        }
    }
}

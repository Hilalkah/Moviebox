//
//  MockTopMoviesService.swift
//  Moviebox
//
//  Created by Hilal Kahraman on 4.02.2026.
//

import Foundation
import Combine

final class MockTopMoviesService: NetworkManagerProtocol {
    var movies: [Movie] = []
    
    func fetch<T: BaseRequest>(with requestModel: T) -> AnyPublisher<T.responseModel, Error> {
        let data = TopMoviesResponseModel(results: movies)
        return Just(data as! T.responseModel)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

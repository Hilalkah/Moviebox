//
//  NetworkManager.swift
//  Moviebox
//
//  Created by Hilal Kahraman on 13.02.2026.
//

import Foundation
import Combine

protocol NetworkManagerProtocol {
    func fetch<T: BaseRequest>(with requestModel: T) -> AnyPublisher<T.responseModel, Error>
}

final class NetworkManager: NetworkManagerProtocol {
    
    let urlSession: URLSession
    
    init(urlSession: URLSession = .shared) {
        self.urlSession = urlSession
    }
    
    func fetch<T: BaseRequest>(with requestModel: T) -> AnyPublisher<T.responseModel, Error> {
        
        var urlComponents = URLComponents(url: requestModel.baseUrl, resolvingAgainstBaseURL: false)
        urlComponents?.path = requestModel.path
        urlComponents?.queryItems = requestModel.urlQueryItems
        
        guard let url = urlComponents?.url else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = requestModel.httpMethod?.rawValue
        
        return urlSession
            .dataTaskPublisher(for: urlRequest)
            .tryMap { data, response in
                
                guard let response = response as? HTTPURLResponse,
                      (200..<299).contains(response.statusCode) else {
                    throw URLError(.badServerResponse)
                }
                
                return data
            }
            .decode(
                type: T.responseModel.self,
                decoder: Decoders.dateDecoder
            )
            .eraseToAnyPublisher()
        
    }
}

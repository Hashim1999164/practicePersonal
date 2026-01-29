//
//  Network.swift
//  Glovo
//
//  Created by shh on 29/01/2026.
//

import Foundation

class Network {

    private let dataProvider: URLSession
    
    init(dataProvider: URLSession = .shared) {
        self.dataProvider = dataProvider
    }
    
    func request<T: HTTPEndpoint>(endpoint: T) async throws -> T.Decoder.ResultType {
        
        print(endpoint)
        
        guard let url = endpoint.urlQueries?.url else {
            throw NetworkError.genericError
        }
        
        var request = URLRequest(url: url)
        
        endpoint.headers?.forEach{
            request.setValue($0.value, forHTTPHeaderField: $0.key)
        }
        
        request.timeoutInterval = 5
        
        try request.httpBody = endpoint.body
        
        request.httpMethod = endpoint.httpMethod.rawValue
        print(request)
        let (data, urlResponse) = try await dataProvider.data(for: request)
        
        if let response = urlResponse as? HTTPURLResponse {
            if response.statusCode != 200 {
                throw NetworkError.genericError
            }
        }
        do {
            let data = try endpoint.decoder.decode(data: data)
            return data
        } catch {
            throw NetworkError.notFound
        }
        
    }
    
    
}

protocol AppError: Error {}

enum NetworkError: AppError {
    case genericError
    case notFound
}

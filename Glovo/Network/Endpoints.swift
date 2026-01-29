//
//  Endpoints.swift
//  Glovo
//
//  Created by shh on 29/01/2026.
//

import Foundation

struct Endpoints {
    
    static var baseUrl: String = "https://697acec40e6ff62c3c5a2979.mockapi.io/"
    
    struct OrderService: HTTPEndpoint {
        
        
        var pageNo: String?
        var offSet: String?
        var limit: String?
        
        var path: String {
            return "api/getOrderData/Order"
        }
        var httpMethod: HTTPMethod {
            return .get
        }
        var body: Data?
        var headers: [String : String]?
        
        var urlQueries: URLComponents? {
            var queries = URLComponents(string: baseUrl + path)
            queries?.queryItems = [
                ("pageno", pageNo),
                ("limit", limit),
                ("offset", offSet)
            ].compactMap { key, value in
                value.flatMap { URLQueryItem(name: key, value: $0) }
            }
            return queries ?? URLComponents(string: baseUrl + path)
        }
        
        var decoder: JsonResponseDecoder<[Order]> {
            JsonResponseDecoder<[Order]>()
        }
        
    }
    
}

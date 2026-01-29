//
//  HTTPEndpoint.swift
//  Glovo
//
//  Created by shh on 29/01/2026.
//


import Foundation

protocol HTTPEndpoint {
    associatedtype Decoder: ResponseDecoder
    
    var path: String { get }
    var httpMethod: HTTPMethod { get }
    var body: Data? { get throws }
    var headers: [String: String]? { get }
    var urlQueries: URLComponents? { get }
    var decoder: Decoder { get }
}

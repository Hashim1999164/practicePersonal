//
//  ResponseDecoder.swift
//  Glovo
//
//  Created by shh on 29/01/2026.
//

import Foundation

protocol ResponseDecoder {
    associatedtype ResultType
    func decode(data: Data) throws -> ResultType
}

class JsonResponseDecoder<ResultType: Decodable>: ResponseDecoder {
    func decode(data: Data) throws -> ResultType {
        do {
            let data = try JSONDecoder().decode(ResultType.self, from: data)
            return data
        } catch let decodingError {
            print(decodingError)
            throw NetworkError.genericError
        }
    }
    
}

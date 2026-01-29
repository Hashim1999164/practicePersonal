//
//  OrderService.swift
//  Glovo
//
//  Created by shh on 29/01/2026.
//
import Foundation

enum OrderError: AppError {
    case network(NetworkError)
    case decoding
    case unknown
    case notFound
}

protocol OrderServiceProtocol {
    func fetchOrders() async throws -> [Order]
}

class OrderService: OrderServiceProtocol {
    
    let networkService: Network
    
    init(networkService: Network = Network()) {
        self.networkService = networkService
    }
    
    func fetchOrders() async throws -> [Order] {
        do {
            let order = try await self.networkService.request(endpoint: Endpoints.OrderService())
            return order
        } catch let netError as NetworkError {
            switch netError {
            case .genericError:
                throw OrderError.network(.genericError)
            case .notFound:
                throw OrderError.unknown
            }
        } catch {
            throw OrderError.unknown
        }
        
    }
}

class MockOrderService: OrderServiceProtocol {
    
    private let error: OrderError?
    private let data: [Order]?
    
    init(error: OrderError) {
        self.error = error
        self.data = nil
    }
    
    init(data: [Order]) {
        self.data = data
        self.error = nil
    }
    
    func fetchOrders() async throws -> [Order] {
        if self.error != nil {
            throw OrderError.unknown
        } else {
            return data ?? []
        }
        
    }
}

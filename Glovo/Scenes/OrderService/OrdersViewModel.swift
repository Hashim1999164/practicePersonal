//
//  OrdersViewModel.swift
//  Glovo
//
//  Created by shh on 29/01/2026.
//

import Foundation

enum OrderViewState {
    case loading
    case failed
    case success
}

protocol OrdersViewModelDelegate {
    func orderDataUpdated(data: [Order])
    func orderDataError(error: String)
    func updateState(state: OrderViewState)
}

class OrdersViewModel {
    
    var delegate: OrdersViewModelDelegate?
    let service: OrderServiceProtocol?
    
    var orderData: [Order] = []
    var isLoading: Bool? = false
    
    init(service: OrderServiceProtocol) {
        self.service = service
    }
    
    func updateStateFor(state: OrderViewState) {
        delegate?.updateState(state: state)
    }
    
    func fetchOrders() {
        
        delegate?.updateState(state: .loading)
        
        Task {
            do {
                let orderData = try await self.service?.fetchOrders()
                self.orderData = orderData ?? []
                self.sortData()
            } catch let error as OrderError {
                self.orderData = []
                self.orderErrorCallback(error: error)
                self.updateStateFor(state: .failed)
            }
        }
    }
    
    func sortData() {
        
        orderData.sort {
            
            if $0.priority == $1.priority {
                return $0.status != "pending"
            }
            return $1.priority > $0.priority
        }
        
        self.orderDataCallback(data: self.orderData)
        self.updateStateFor(state: .success)
    }
    
    func filterOrder(filterValue: String) {
        
        if filterValue == "" {
            self.orderDataCallback(data: self.orderData)
            return
        }
        
        
        let filteredData = orderData.filter {
            return $0.customerName.contains(filterValue)
        }
        
        self.orderDataCallback(data: filteredData)
       
        
    }
    
    func orderDataCallback(data: [Order]) {
        self.delegate?.orderDataUpdated(data: data)
    }
    
    func orderErrorCallback(error: OrderError) {
        switch error {
        case .network(_):
            self.delegate?.orderDataError(error: "Network Error Occured")
        case .decoding:
            self.delegate?.orderDataError(error: "Decoding Error Occured")
        case .unknown:
            self.delegate?.orderDataError(error: "Unknown Error Occured")
        case .notFound:
            self.delegate?.orderDataError(error: "Data Not Found")
        }
        
    }
    
}

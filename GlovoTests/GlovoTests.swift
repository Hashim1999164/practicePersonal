//
//  GlovoTests.swift
//  GlovoTests
//
//  Created by shh on 27/01/2026.
//

import XCTest
@testable import Glovo

final class GlovoTests: XCTestCase {
    
    var mockDataViewModel: OrdersViewModel? = nil

    func testOrdersViewModel_whenServiceFails_shouldHandleError() async throws {
        
        let sut = makeSut(error: .unknown)
        mockDataViewModel = OrdersViewModel(service: sut)
        
        await mockDataViewModel?.fetchOrders()
        
        XCTAssertTrue(mockDataViewModel?.orderData.isEmpty ?? false, "Orders should be empty on failure")
    }
    
    func testOrdersViewModel_whenServiceSucceeds_shouldPopulateOrders() async throws {

        let order = Order(id: "1", customerName: "hashim", status: "processing")
        let sut = makeSut(data: [order])
        mockDataViewModel = OrdersViewModel(service: sut)
        
        await mockDataViewModel?.fetchOrders()
        
        XCTAssertEqual(mockDataViewModel?.orderData.count, 1, "Orders count should be 1")
        XCTAssertEqual(mockDataViewModel?.orderData.first?.customerName, "hashim", "First order's customer name should match")
    }
    
    private func makeSut(error: OrderError) -> OrderServiceProtocol {
        MockOrderService(error: error)
    }
    
    private func makeSut(data: [Order]) -> OrderServiceProtocol {
        MockOrderService(data: data)
    }

}

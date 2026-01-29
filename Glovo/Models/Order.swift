//
//  Order.swift
//  Glovo
//
//  Created for Glovo iOS Live Coding Interview.
//

import Foundation

/// Model for an order. Used by legacy OrdersViewController and for Task 3 sorting.
/// - Note: For Task 3, use `priority` (1 = highest) and `createdAt` for custom sort.
struct Order: Decodable {
    let id: String
    let customerName: String
    let status: String
    let priority: Int
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case customerName = "customer_name"
        case status
        case priority
        case createdAt = "created_at"
    }

    init(id: String, customerName: String, status: String, priority: Int = 0, createdAt: String = "") {
        self.id = id
        self.customerName = customerName
        self.status = status
        self.priority = priority
        self.createdAt = createdAt
    }

}

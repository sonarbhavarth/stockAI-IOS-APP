//
//  StockModel.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import Foundation

struct Stock: Codable, Identifiable {
    let id = UUID()
    let symbol: String
    let name: String
    let price: Double
    let change: Double
    let changePercent: Double
    
    var isPositive: Bool {
        change >= 0
    }
}

struct StockQuote: Codable {
    let symbol: String
    let companyName: String
    let latestPrice: Double
    let change: Double
    let changePercent: Double
}
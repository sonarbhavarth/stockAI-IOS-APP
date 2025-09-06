//
//  StockServiceExtension.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import Foundation

extension StockService {
    func getPolygonParams(for timeframe: String) -> (Int, String, String, String) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let today = Date()
        
        switch timeframe {
        case "1D":
            let from = Calendar.current.date(byAdding: .day, value: -7, to: today) ?? today
            return (5, "minute", dateFormatter.string(from: from), dateFormatter.string(from: today))
        case "1W":
            let from = Calendar.current.date(byAdding: .weekOfYear, value: -2, to: today) ?? today
            return (15, "minute", dateFormatter.string(from: from), dateFormatter.string(from: today))
        case "1M":
            let from = Calendar.current.date(byAdding: .month, value: -2, to: today) ?? today
            return (1, "hour", dateFormatter.string(from: from), dateFormatter.string(from: today))
        case "3M":
            let from = Calendar.current.date(byAdding: .month, value: -4, to: today) ?? today
            return (1, "day", dateFormatter.string(from: from), dateFormatter.string(from: today))
        case "1Y":
            let from = Calendar.current.date(byAdding: .year, value: -1, to: today) ?? today
            return (1, "day", dateFormatter.string(from: from), dateFormatter.string(from: today))
        default:
            let from = Calendar.current.date(byAdding: .day, value: -7, to: today) ?? today
            return (5, "minute", dateFormatter.string(from: from), dateFormatter.string(from: today))
        }
    }
}
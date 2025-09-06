//
//  StockRowView.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import SwiftUI

struct StockRowView: View {
    let stock: Stock
    @StateObject private var stockService = StockService()
    @State private var aiRecommendation = ""
    
    private var currencySymbol: String {
        stockService.isIndianStock(stock.symbol) ? "₹" : "$"
    }
    
    private var stockTypeColor: Color {
        stockService.isIndianStock(stock.symbol) ? .orange : .blue
    }
    
    private var recommendationColor: Color {
        switch aiRecommendation {
        case "BUY": return .green
        case "SELL": return .red
        default: return .orange
        }
    }
    
    private var recommendationIcon: String {
        switch aiRecommendation {
        case "BUY": return "arrow.up.circle.fill"
        case "SELL": return "arrow.down.circle.fill"
        default: return "pause.circle.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Stock symbol circle with currency indicator
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [stockTypeColor.opacity(0.8), stockTypeColor.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 50, height: 50)
                
                VStack(spacing: 2) {
                    Text(String(stock.symbol.prefix(2)))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(currencySymbol)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(stock.symbol)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    if !aiRecommendation.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: recommendationIcon)
                                .font(.system(size: 12))
                                .foregroundColor(recommendationColor)
                            
                            Text(aiRecommendation)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(recommendationColor)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(recommendationColor.opacity(0.1))
                        )
                    }
                }
                
                Text(stock.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                Text("\(currencySymbol)\(stock.price, specifier: "%.2f")")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                HStack(spacing: 6) {
                    Image(systemName: stock.isPositive ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 12, weight: .bold))
                    
                    Text("\(stock.change >= 0 ? "+" : "")\(stock.change, specifier: "%.2f") (\(stock.changePercent, specifier: "%.2f")%)")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(stock.isPositive ? Color.green : Color.red)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(stock.isPositive ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .onAppear {
            loadAIRecommendation()
        }
    }
    
    private func loadAIRecommendation() {
        stockService.getStockRecommendation(for: stock) { recommendation in
            self.aiRecommendation = recommendation
        }
    }
}
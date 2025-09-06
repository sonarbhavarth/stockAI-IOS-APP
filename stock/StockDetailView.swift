//
//  StockDetailView.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import SwiftUI
import Charts

struct StockDetailView: View {
    let stock: Stock
    @StateObject private var stockService = StockService()
    @EnvironmentObject var coreDataService: CoreDataService
    @State private var candleData: [CandleData] = []
    @State private var selectedTimeframe = "1D"
    @State private var chartType = "Line"
    @State private var isLoading = false
    @State private var aiAnalysis = "Loading AI analysis..."
    
    private var isInWatchlist: Bool {
        coreDataService.watchlist.contains(stock.symbol)
    }
    
    private var currencySymbol: String {
        isIndianStock ? "₹" : "$"
    }
    
    private var isIndianStock: Bool {
        let indianStocks = ["RELIANCE", "TCS", "INFY", "HDFCBANK", "ICICIBANK", 
                           "HINDUNILVR", "ITC", "SBIN", "BHARTIARTL", "KOTAKBANK",
                           "LT", "ASIANPAINT", "MARUTI", "HCLTECH", "AXISBANK",
                           "WIPRO", "ULTRACEMCO", "NESTLEIND", "POWERGRID", "TATAMOTORS"]
        return indianStocks.contains(stock.symbol)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    HStack {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .frame(width: 60, height: 60)
                            
                            Text(String(stock.symbol.prefix(2)))
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(stock.symbol)
                                .font(.system(size: 28, weight: .bold))
                            Text(stock.name)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("\(currencySymbol)\(stock.price, specifier: "%.2f")")
                                .font(.system(size: 36, weight: .bold))
                            
                            HStack(spacing: 8) {
                                Image(systemName: stock.isPositive ? "arrow.up.right" : "arrow.down.right")
                                    .font(.system(size: 14, weight: .bold))
                                
                                Text("\(stock.change >= 0 ? "+" : "")\(stock.change, specifier: "%.2f") (\(stock.changePercent, specifier: "%.2f")%)")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(stock.isPositive ? .green : .red)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(stock.isPositive ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                            )
                        }
                        
                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                
                // Chart type selector
                HStack(spacing: 0) {
                    ForEach(["Line", "Candle"], id: \.self) { type in
                        Button(type) {
                            chartType = type
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(chartType == type ? .white : .primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            chartType == type ?
                            LinearGradient(colors: [.green, .blue], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [.clear], startPoint: .leading, endPoint: .trailing)
                        )
                    }
                }
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 20)
                
                // Timeframe selector
                HStack(spacing: 0) {
                    ForEach(["1D", "1W", "1M", "3M", "1Y"], id: \.self) { timeframe in
                        Button(timeframe) {
                            selectedTimeframe = timeframe
                            fetchChartData()
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(selectedTimeframe == timeframe ? .white : .primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedTimeframe == timeframe ?
                            LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [.clear], startPoint: .leading, endPoint: .trailing)
                        )
                    }
                }
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 20)
                
                // AI Analysis Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 20))
                            .foregroundColor(.purple)
                        
                        Text("AI Analysis")
                            .font(.system(size: 20, weight: .bold))
                        
                        Spacer()
                        
                        if aiAnalysis == "Loading AI analysis..." {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(aiAnalysis)
                                .font(.system(size: 15, weight: .medium))
                                .lineSpacing(4)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 16)
                        }
                    }
                    .frame(height: 220)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [Color.purple.opacity(0.05), Color.blue.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.purple.opacity(0.2), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
                )
                .padding(.horizontal, 20)
                
                // Chart
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("\(chartType) Chart")
                            .font(.system(size: 20, weight: .bold))
                        
                        Spacer()
                        
                        if isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    if candleData.isEmpty {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                            .frame(height: 300)
                            .overlay(
                                Text("No data available")
                                    .foregroundColor(.secondary)
                            )
                            .padding(.horizontal, 20)
                    } else {
                        if chartType == "Line" {
                            Chart(candleData) { data in
                                LineMark(
                                    x: .value("Time", Date(timeIntervalSince1970: data.timestamp)),
                                    y: .value("Price", data.close)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .lineStyle(StrokeStyle(lineWidth: 2))
                                
                                AreaMark(
                                    x: .value("Time", Date(timeIntervalSince1970: data.timestamp)),
                                    y: .value("Price", data.close)
                                )
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.3), .purple.opacity(0.1)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            }
                            .frame(height: 300)
                            .padding(.horizontal, 20)
                        } else {
                            Chart(candleData) { data in
                                RectangleMark(
                                    x: .value("Time", Date(timeIntervalSince1970: data.timestamp)),
                                    yStart: .value("Low", min(data.open, data.close)),
                                    yEnd: .value("High", max(data.open, data.close))
                                )
                                .foregroundStyle(data.close >= data.open ? .green : .red)
                                .opacity(0.8)
                                
                                RuleMark(
                                    x: .value("Time", Date(timeIntervalSince1970: data.timestamp)),
                                    yStart: .value("Low", data.low),
                                    yEnd: .value("High", data.high)
                                )
                                .foregroundStyle(data.close >= data.open ? .green : .red)
                                .lineStyle(StrokeStyle(lineWidth: 1))
                            }
                            .frame(height: 300)
                            .padding(.horizontal, 20)
                        }
                    }
                }
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.05), radius: 8)
                )
                .padding(.horizontal, 20)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(stock.symbol)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    if isInWatchlist {
                        coreDataService.removeFromWatchlist(symbol: stock.symbol)
                    } else {
                        coreDataService.addToWatchlist(symbol: stock.symbol)
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: isInWatchlist ? "star.fill" : "star")
                        Text(isInWatchlist ? "Watching" : "Watch")
                            .font(.caption)
                    }
                    .foregroundColor(isInWatchlist ? .orange : .primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(isInWatchlist ? Color.orange.opacity(0.1) : Color(.systemGray6))
                    )
                }
            }
        }
        .onAppear {
            fetchChartData()
            loadAIAnalysis()
        }
    }
    
    private func fetchChartData() {
        isLoading = true
        stockService.fetchCandleData(symbol: stock.symbol, timeframe: selectedTimeframe) { data in
            self.candleData = data
            self.isLoading = false
        }
    }
    
    private func loadAIAnalysis() {
        stockService.generateAIAnalysis(for: stock) { analysis in
            self.aiAnalysis = analysis
        }
    }
}
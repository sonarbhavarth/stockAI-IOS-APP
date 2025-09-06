//
//  USPortfolioView.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import SwiftUI

struct USPortfolioView: View {
    @EnvironmentObject var coreDataService: CoreDataService
    @StateObject private var stockService = StockService()
    @State private var portfolioStocks: [(PortfolioStock, Stock)] = []
    @State private var showingAddStock = false
    
    var usPortfolioStocks: [(PortfolioStock, Stock)] {
        portfolioStocks.filter { !stockService.isIndianStock($0.1.symbol) }
    }
    
    var totalValue: Double {
        usPortfolioStocks.reduce(0) { total, item in
            total + (item.1.price * item.0.shares)
        }
    }
    
    var totalGainLoss: Double {
        usPortfolioStocks.reduce(0) { total, item in
            let currentValue = item.1.price * item.0.shares
            let purchaseValue = item.0.purchasePrice * item.0.shares
            return total + (currentValue - purchaseValue)
        }
    }
    
    var body: some View {
        VStack {
            // Portfolio Summary
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Total Value")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("$\(totalValue, specifier: "%.2f")")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Gain/Loss")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(totalGainLoss >= 0 ? "+" : "")$\(totalGainLoss, specifier: "%.2f")")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(totalGainLoss >= 0 ? .green : .red)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.blue.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.blue.opacity(0.2), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            if usPortfolioStocks.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "briefcase")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("No US stocks in portfolio")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    Button("Add Stock") {
                        showingAddStock = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(usPortfolioStocks, id: \.0.id) { portfolioStock, currentStock in
                            PortfolioRowView(
                                portfolioStock: portfolioStock,
                                currentStock: currentStock
                            )
                        }
                    }
                    .padding(.top, 20)
                }
                .background(Color(.systemGroupedBackground))
            }
        }
        .navigationTitle("US Portfolio")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Add") {
                    showingAddStock = true
                }
            }
        }
        .sheet(isPresented: $showingAddStock) {
            AddStockView()
        }
        .onAppear {
            loadPortfolioStocks()
        }
        .onChange(of: coreDataService.portfolioStocks) {
            loadPortfolioStocks()
        }
    }
    
    private func loadPortfolioStocks() {
        let portfolio = coreDataService.portfolioStocks
        
        let group = DispatchGroup()
        var stocks: [(PortfolioStock, Stock)] = []
        
        for portfolioStock in portfolio {
            group.enter()
            stockService.fetchCurrentPrice(symbol: portfolioStock.symbol) { stock in
                if let stock = stock {
                    stocks.append((portfolioStock, stock))
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            self.portfolioStocks = stocks.sorted { $0.1.symbol < $1.1.symbol }
        }
    }
}
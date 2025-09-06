//
//  IndianStocksView.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import SwiftUI

struct IndianStocksView: View {
    @StateObject private var stockService = StockService()
    @State private var searchText = ""
    
    var indianStocks: [Stock] {
        stockService.stocks.filter { stockService.isIndianStock($0.symbol) }
    }
    
    var indianSuggestions: [String] {
        stockService.suggestions.filter { stockService.isIndianStock($0) }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                if stockService.isLoading {
                    ProgressView("Loading Indian stocks...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            if !indianSuggestions.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Suggestions")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.primary)
                                        .padding(.horizontal, 20)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 12) {
                                            ForEach(indianSuggestions, id: \.self) { suggestion in
                                                Button(suggestion) {
                                                    stockService.addStock(symbol: suggestion)
                                                    searchText = ""
                                                }
                                                .font(.system(size: 16, weight: .semibold))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 20)
                                                .padding(.vertical, 12)
                                                .background(
                                                    LinearGradient(
                                                        colors: [Color.orange, Color.red],
                                                        startPoint: .leading,
                                                        endPoint: .trailing
                                                    )
                                                )
                                                .clipShape(Capsule())
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                    }
                                }
                                .padding(.bottom, 20)
                            }
                            
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Indian Markets (NSE/BSE)")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, 20)
                                
                                ForEach(indianStocks) { stock in
                                    NavigationLink(destination: StockDetailView(stock: stock)) {
                                        StockRowView(stock: stock)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                        .padding(.top, 20)
                    }
                    .background(Color(.systemGroupedBackground))
                    .refreshable {
                        stockService.fetchStocks()
                    }
                }
            }
            .navigationTitle("Indian Markets")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search by symbol or company (Reliance, TCS, etc.)")
            .onChange(of: searchText) {
                stockService.updateSuggestions(for: searchText)
            }
            .onSubmit(of: .search) {
                if !searchText.isEmpty {
                    stockService.addStock(symbol: searchText)
                    searchText = ""
                }
            }
            .onAppear {
                stockService.fetchStocks()
            }
        }
    }
}
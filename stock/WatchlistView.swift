//
//  WatchlistView.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import SwiftUI

struct WatchlistView: View {
    @EnvironmentObject var coreDataService: CoreDataService
    @StateObject private var stockService = StockService()
    @State private var watchlistStocks: [Stock] = []
    @State private var showingAddStock = false
    @State private var showingCreateWatchlist = false
    
    var body: some View {
        NavigationView {
            VStack {
                // Watchlist Selector
                if coreDataService.watchlists.count > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(coreDataService.watchlists) { watchlist in
                                Button(watchlist.name) {
                                    coreDataService.currentWatchlistId = watchlist.id
                                    loadWatchlistStocks()
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(coreDataService.currentWatchlistId == watchlist.id ? .white : .primary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    coreDataService.currentWatchlistId == watchlist.id ?
                                    LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing) :
                                    LinearGradient(colors: [Color(.systemGray6)], startPoint: .leading, endPoint: .trailing)
                                )
                                .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 10)
                }
                
                if watchlistStocks.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "heart.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("No stocks in \(coreDataService.currentWatchlist.name)")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("Add stocks to your watchlist to track them here")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button("Add Stock") {
                            showingAddStock = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(watchlistStocks) { stock in
                                NavigationLink(destination: StockDetailView(stock: stock)) {
                                    StockRowView(stock: stock)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button("Remove") {
                                        coreDataService.removeFromWatchlist(symbol: stock.symbol)
                                        loadWatchlistStocks()
                                    }
                                    .tint(.red)
                                }
                            }
                        }
                        .padding(.top, 20)
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle(coreDataService.currentWatchlist.name)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button("Create New Watchlist") {
                            showingCreateWatchlist = true
                        }
                        
                        if coreDataService.watchlists.count > 1 {
                            Divider()
                            ForEach(coreDataService.watchlists) { watchlist in
                                if watchlist.id != "default" {
                                    Button("Delete \(watchlist.name)", role: .destructive) {
                                        coreDataService.deleteWatchlist(id: watchlist.id)
                                        loadWatchlistStocks()
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        showingAddStock = true
                    }
                }
            }
            .sheet(isPresented: $showingAddStock) {
                AddStockToWatchlistView()
            }
            .sheet(isPresented: $showingCreateWatchlist) {
                CreateWatchlistView()
            }
            .onAppear {
                loadWatchlistStocks()
            }
            .onChange(of: coreDataService.watchlist) {
                loadWatchlistStocks()
            }
        }
    }
    
    private func loadWatchlistStocks() {
        let watchlist = coreDataService.watchlist
        
        let group = DispatchGroup()
        var stocks: [Stock] = []
        
        for symbol in watchlist {
            group.enter()
            stockService.fetchCurrentPrice(symbol: symbol) { stock in
                if let stock = stock {
                    stocks.append(stock)
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            self.watchlistStocks = stocks.sorted { $0.symbol < $1.symbol }
        }
    }
}

struct AddStockToWatchlistView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var coreDataService: CoreDataService
    @StateObject private var stockService = StockService()
    @State private var symbol = ""
    @State private var showingSuggestions = false
    
    private var filteredSuggestions: [(String, String)] {
        guard !symbol.isEmpty else { return [] }
        return stockService.getAllStocks().filter { stock in
            stock.0.lowercased().contains(symbol.lowercased()) ||
            stock.1.lowercased().contains(symbol.lowercased())
        }.prefix(8).map { $0 }
    }
    
    private var usStockSuggestions: [(String, String)] {
        filteredSuggestions.filter { !stockService.isIndianStock($0.0) }
    }
    
    private var indianStockSuggestions: [(String, String)] {
        filteredSuggestions.filter { stockService.isIndianStock($0.0) }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                Form {
                    Section("Add Stock to \(coreDataService.currentWatchlist.name)") {
                        VStack(alignment: .leading) {
                            TextField("Symbol (e.g., AAPL, RELIANCE)", text: $symbol)
                                .textInputAutocapitalization(.characters)
                                .onChange(of: symbol) {
                                    showingSuggestions = !symbol.isEmpty && !filteredSuggestions.isEmpty
                                }
                            
                            if showingSuggestions {
                                VStack(alignment: .leading, spacing: 12) {
                                    // US Stocks Section
                                    if !usStockSuggestions.isEmpty {
                                        VStack(alignment: .leading, spacing: 0) {
                                            HStack {
                                                Text("US Stocks ($)")
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(.blue)
                                                Spacer()
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.top, 8)
                                            
                                            ForEach(usStockSuggestions, id: \.0) { suggestion in
                                                Button(action: {
                                                    symbol = suggestion.0
                                                    showingSuggestions = false
                                                }) {
                                                    HStack {
                                                        Text("$")
                                                            .font(.caption)
                                                            .foregroundColor(.blue)
                                                            .frame(width: 20)
                                                        
                                                        VStack(alignment: .leading) {
                                                            Text(suggestion.0)
                                                                .font(.headline)
                                                                .foregroundColor(.primary)
                                                            Text(suggestion.1)
                                                                .font(.caption)
                                                                .foregroundColor(.secondary)
                                                        }
                                                        Spacer()
                                                    }
                                                    .padding(.vertical, 8)
                                                    .padding(.horizontal, 12)
                                                }
                                                .buttonStyle(PlainButtonStyle())
                                                
                                                if suggestion.0 != usStockSuggestions.last?.0 {
                                                    Divider()
                                                }
                                            }
                                        }
                                        .background(Color.blue.opacity(0.05))
                                        .cornerRadius(8)
                                    }
                                    
                                    // Indian Stocks Section
                                    if !indianStockSuggestions.isEmpty {
                                        VStack(alignment: .leading, spacing: 0) {
                                            HStack {
                                                Text("Indian Stocks (₹)")
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                                    .foregroundColor(.orange)
                                                Spacer()
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.top, 8)
                                            
                                            ForEach(indianStockSuggestions, id: \.0) { suggestion in
                                                Button(action: {
                                                    symbol = suggestion.0
                                                    showingSuggestions = false
                                                }) {
                                                    HStack {
                                                        Text("₹")
                                                            .font(.caption)
                                                            .foregroundColor(.orange)
                                                            .frame(width: 20)
                                                        
                                                        VStack(alignment: .leading) {
                                                            Text(suggestion.0)
                                                                .font(.headline)
                                                                .foregroundColor(.primary)
                                                            Text(suggestion.1)
                                                                .font(.caption)
                                                                .foregroundColor(.secondary)
                                                        }
                                                        Spacer()
                                                    }
                                                    .padding(.vertical, 8)
                                                    .padding(.horizontal, 12)
                                                }
                                                .buttonStyle(PlainButtonStyle())
                                                
                                                if suggestion.0 != indianStockSuggestions.last?.0 {
                                                    Divider()
                                                }
                                            }
                                        }
                                        .background(Color.orange.opacity(0.05))
                                        .cornerRadius(8)
                                    }
                                }
                                .padding(.top, 4)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Stock")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        if !symbol.isEmpty {
                            coreDataService.addToWatchlist(symbol: symbol.uppercased())
                            dismiss()
                        }
                    }
                    .disabled(symbol.isEmpty)
                }
            }
        }
    }
}

struct CreateWatchlistView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var coreDataService: CoreDataService
    @State private var watchlistName = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("New Watchlist") {
                    TextField("Watchlist Name", text: $watchlistName)
                }
            }
            .navigationTitle("Create Watchlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        if !watchlistName.isEmpty {
                            coreDataService.createWatchlist(name: watchlistName)
                            dismiss()
                        }
                    }
                    .disabled(watchlistName.isEmpty)
                }
            }
        }
    }
}
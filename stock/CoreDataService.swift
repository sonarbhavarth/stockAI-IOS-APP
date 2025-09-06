//
//  CoreDataService.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import Foundation

class CoreDataService: ObservableObject {
    @Published var watchlists: [Watchlist] = []
    @Published var currentWatchlistId: String = "default"
    @Published var portfolioStocks: [PortfolioStock] = []
    
    private let watchlistsKey = "user_watchlists"
    private let portfolioKey = "user_portfolio"
    
    var currentWatchlist: Watchlist {
        watchlists.first { $0.id == currentWatchlistId } ?? Watchlist(id: "default", name: "My Watchlist", symbols: [])
    }
    
    var watchlist: [String] {
        currentWatchlist.symbols
    }
    
    init() {
        loadWatchlists()
        loadPortfolio()
    }
    
    // MARK: - Watchlist Methods
    func addToWatchlist(symbol: String) {
        guard !watchlist.contains(symbol) else { return }
        
        if let index = watchlists.firstIndex(where: { $0.id == currentWatchlistId }) {
            watchlists[index].symbols.append(symbol)
        } else {
            let newWatchlist = Watchlist(id: currentWatchlistId, name: "My Watchlist", symbols: [symbol])
            watchlists.append(newWatchlist)
        }
        saveWatchlists()
    }
    
    func removeFromWatchlist(symbol: String) {
        if let index = watchlists.firstIndex(where: { $0.id == currentWatchlistId }) {
            watchlists[index].symbols.removeAll { $0 == symbol }
            saveWatchlists()
        }
    }
    
    func createWatchlist(name: String) {
        let newId = UUID().uuidString
        let newWatchlist = Watchlist(id: newId, name: name, symbols: [])
        watchlists.append(newWatchlist)
        currentWatchlistId = newId
        saveWatchlists()
    }
    
    func deleteWatchlist(id: String) {
        watchlists.removeAll { $0.id == id }
        if currentWatchlistId == id {
            currentWatchlistId = watchlists.first?.id ?? "default"
        }
        saveWatchlists()
    }
    
    private func loadWatchlists() {
        if let data = UserDefaults.standard.data(forKey: watchlistsKey),
           let decoded = try? JSONDecoder().decode([Watchlist].self, from: data) {
            watchlists = decoded
        }
        
        if watchlists.isEmpty {
            let defaultWatchlist = Watchlist(id: "default", name: "My Watchlist", symbols: [])
            watchlists = [defaultWatchlist]
        }
    }
    
    private func saveWatchlists() {
        if let encoded = try? JSONEncoder().encode(watchlists) {
            UserDefaults.standard.set(encoded, forKey: watchlistsKey)
        }
    }
    
    // MARK: - Portfolio Methods
    func addPortfolioStock(symbol: String, shares: Double, purchasePrice: Double) {
        let portfolioStock = PortfolioStock(
            symbol: symbol,
            shares: shares,
            purchasePrice: purchasePrice,
            purchaseDate: Date()
        )
        portfolioStocks.append(portfolioStock)
        savePortfolio()
    }
    
    func removePortfolioStock(id: UUID) {
        portfolioStocks.removeAll { $0.id == id }
        savePortfolio()
    }
    
    private func loadPortfolio() {
        if let data = UserDefaults.standard.data(forKey: portfolioKey),
           let decoded = try? JSONDecoder().decode([PortfolioStock].self, from: data) {
            portfolioStocks = decoded
        }
    }
    
    private func savePortfolio() {
        if let encoded = try? JSONEncoder().encode(portfolioStocks) {
            UserDefaults.standard.set(encoded, forKey: portfolioKey)
        }
    }
    

}

struct Watchlist: Identifiable, Codable {
    let id: String
    let name: String
    var symbols: [String]
}

struct PortfolioStock: Identifiable, Equatable, Codable {
    let id = UUID()
    let symbol: String
    let shares: Double
    let purchasePrice: Double
    let purchaseDate: Date
    
    static func == (lhs: PortfolioStock, rhs: PortfolioStock) -> Bool {
        lhs.id == rhs.id
    }
}
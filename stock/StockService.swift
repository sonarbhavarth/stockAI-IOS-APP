//
//  StockService.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import Foundation

struct PolygonQuoteResponse: Codable {
    let results: [PolygonQuote]
    let status: String
}

struct PolygonQuote: Codable {
    let c: Double  // close price
    let h: Double  // high
    let l: Double  // low
    let o: Double  // open
    let v: Double  // volume
    let t: Double  // timestamp
}

struct CandleData: Identifiable {
    let id = UUID()
    let timestamp: Double
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double
}

struct PolygonAggResponse: Codable {
    let results: [PolygonCandle]?
    let status: String
    let count: Int?
    let error: String?
    let message: String?
}

struct PolygonCandle: Codable {
    let c: Double  // close
    let h: Double  // high
    let l: Double  // low
    let o: Double  // open
    let t: Double  // timestamp
    let v: Double  // volume
}

class StockService: ObservableObject {
    @Published var stocks: [Stock] = []
    @Published var isLoading = false
    @Published var suggestions: [String] = []
    
    private let geminiAI = GeminiAIService()
    
    private let polygonApiKey = "YOUR_POLYGON_API_KEY_HERE"
    private var symbols = ["AAPL", "GOOGL", "MSFT", "TSLA", "AMZN", "RELIANCE", "TCS", "INFY", "HDFCBANK", "ICICIBANK"]
    private var lastAPICall = Date()
    private let apiCallInterval: TimeInterval = 15 // 15 seconds between calls
    private let companyNames = [
        "AAPL": "Apple Inc.",
        "GOOGL": "Alphabet Inc.",
        "MSFT": "Microsoft Corp.",
        "TSLA": "Tesla Inc.",
        "AMZN": "Amazon.com Inc.",
        "NVDA": "NVIDIA Corporation",
        "META": "Meta Platforms Inc.",
        "NFLX": "Netflix Inc.",
        "AMD": "Advanced Micro Devices",
        "UBER": "Uber Technologies",
        "SNAP": "Snap Inc.",
        "ZOOM": "Zoom Video Communications",
        "PYPL": "PayPal Holdings",
        "INTC": "Intel Corporation",
        "ORCL": "Oracle Corporation",
        "CRM": "Salesforce Inc.",
        "ADBE": "Adobe Inc.",
        "BABA": "Alibaba Group",
        "DIS": "Walt Disney Company",
        "V": "Visa Inc.",
        "MA": "Mastercard Inc.",
        "JPM": "JPMorgan Chase",
        "BAC": "Bank of America",
        "COIN": "Coinbase Global",
        "SQ": "Block Inc.",
        "ROKU": "Roku Inc.",
        "TWTR": "Twitter Inc.",
        "SHOP": "Shopify Inc.",
        "SPOT": "Spotify Technology",
        "ZM": "Zoom Video",
        "DOCU": "DocuSign Inc.",
        "CRWD": "CrowdStrike Holdings",
        "OKTA": "Okta Inc.",
        "WMT": "Walmart Inc.",
        "KO": "Coca-Cola Company",
        "PEP": "PepsiCo Inc.",
        "JNJ": "Johnson & Johnson",
        "PG": "Procter & Gamble",
        "HD": "Home Depot Inc.",
        "CVX": "Chevron Corporation",
        "XOM": "Exxon Mobil Corp.",
        "VZ": "Verizon Communications",
        "T": "AT&T Inc.",
        "IBM": "IBM Corp.",
        "GE": "General Electric",
        "F": "Ford Motor Company",
        "GM": "General Motors",
        "NKE": "Nike Inc.",
        "SBUX": "Starbucks Corporation",
        // Indian Stocks
        "RELIANCE": "Reliance Industries Ltd.",
        "TCS": "Tata Consultancy Services",
        "INFY": "Infosys Limited",
        "HDFCBANK": "HDFC Bank Limited",
        "ICICIBANK": "ICICI Bank Limited",
        "HINDUNILVR": "Hindustan Unilever Ltd.",
        "ITC": "ITC Limited",
        "SBIN": "State Bank of India",
        "BHARTIARTL": "Bharti Airtel Limited",
        "KOTAKBANK": "Kotak Mahindra Bank",
        "LT": "Larsen & Toubro Ltd.",
        "ASIANPAINT": "Asian Paints Limited",
        "MARUTI": "Maruti Suzuki India Ltd.",
        "HCLTECH": "HCL Technologies Ltd.",
        "AXISBANK": "Axis Bank Limited",
        "WIPRO": "Wipro Limited",
        "ULTRACEMCO": "UltraTech Cement Ltd.",
        "NESTLEIND": "Nestle India Limited",
        "POWERGRID": "Power Grid Corp. of India",
        "TATAMOTORS": "Tata Motors Limited"
    ]
    
    private let popularStocks = [
        "NVDA", "META", "NFLX", "AMD", "UBER", "SNAP", "ZOOM", "PYPL", 
        "INTC", "ORCL", "CRM", "ADBE", "BABA", "DIS", "V", "MA", "JPM", "BAC",
        "COIN", "SQ", "ROKU", "TWTR", "SHOP", "SPOT", "ZM", "DOCU", "CRWD", "OKTA",
        "HINDUNILVR", "ITC", "SBIN", "BHARTIARTL", "KOTAKBANK", "LT", "ASIANPAINT", 
        "MARUTI", "HCLTECH", "AXISBANK", "WIPRO", "ULTRACEMCO", "NESTLEIND", "POWERGRID", "TATAMOTORS"
    ]
    
    func fetchStocks() {
        isLoading = true
        stocks = []
        
        // Use mock data due to API rate limits
        generateMockStocks()
    }
    
    private func generateMockStocks() {
        let mockPrices = [
            "AAPL": 175.0, "GOOGL": 140.0, "MSFT": 380.0, "TSLA": 250.0, "AMZN": 145.0,
            "RELIANCE": 2500.0, "TCS": 3200.0, "INFY": 1450.0, "HDFCBANK": 1650.0, "ICICIBANK": 950.0
        ]
        var mockStocks: [Stock] = []
        
        for symbol in symbols {
            let basePrice = mockPrices[symbol] ?? (isIndianStock(symbol) ? 1000.0 : 100.0)
            let change = Double.random(in: -50...50)
            let changePercent = (change / basePrice) * 100
            
            let mockStock = Stock(
                symbol: symbol,
                name: companyNames[symbol] ?? symbol,
                price: basePrice + change,
                change: change,
                changePercent: changePercent
            )
            mockStocks.append(mockStock)
        }
        
        DispatchQueue.main.async {
            self.stocks = mockStocks.sorted { $0.symbol < $1.symbol }
            self.isLoading = false
        }
    }
    
    func isIndianStock(_ symbol: String) -> Bool {
        let indianStocks = ["RELIANCE", "TCS", "INFY", "HDFCBANK", "ICICIBANK", 
                           "HINDUNILVR", "ITC", "SBIN", "BHARTIARTL", "KOTAKBANK",
                           "LT", "ASIANPAINT", "MARUTI", "HCLTECH", "AXISBANK",
                           "WIPRO", "ULTRACEMCO", "NESTLEIND", "POWERGRID", "TATAMOTORS"]
        return indianStocks.contains(symbol)
    }
    
    private func fetchPolygonStock(symbol: String, completion: @escaping (Stock?) -> Void) {
        // Use mock data due to API rate limits
        generateMockStock(symbol: symbol, completion: completion)
    }
    
    func fetchCurrentPrice(symbol: String, completion: @escaping (Stock?) -> Void) {
        // Generate mock data due to API rate limits
        generateMockStock(symbol: symbol, completion: completion)
    }
    
    private func generateMockStock(symbol: String, completion: @escaping (Stock?) -> Void) {
        let mockPrices = [
            "AAPL": 175.0, "GOOGL": 140.0, "MSFT": 380.0, "TSLA": 250.0, "AMZN": 145.0,
            "RELIANCE": 2500.0, "TCS": 3200.0, "INFY": 1450.0, "HDFCBANK": 1650.0, "ICICIBANK": 950.0
        ]
        let basePrice = mockPrices[symbol] ?? (isIndianStock(symbol) ? 1000.0 : 100.0)
        let change = Double.random(in: -50...50)
        let changePercent = (change / basePrice) * 100
        
        let stock = Stock(
            symbol: symbol,
            name: companyNames[symbol] ?? symbol,
            price: basePrice + change,
            change: change,
            changePercent: changePercent
        )
        
        DispatchQueue.main.async {
            completion(stock)
        }
    }
    
    func addStock(symbol: String) {
        let upperSymbol = symbol.uppercased()
        guard !symbols.contains(upperSymbol) else { return }
        
        symbols.append(upperSymbol)
        generateMockStock(symbol: upperSymbol) { stock in
            DispatchQueue.main.async {
                if let stock = stock {
                    self.stocks.append(stock)
                    self.stocks.sort { $0.symbol < $1.symbol }
                }
            }
        }
    }
    
    func updateSuggestions(for searchText: String) {
        if searchText.isEmpty {
            suggestions = []
        } else {
            suggestions = popularStocks.filter { stock in
                stock.lowercased().contains(searchText.lowercased()) && !symbols.contains(stock)
            }.prefix(5).map { $0 }
        }
    }
    
    func getAllStocks() -> [(String, String)] {
        return companyNames.map { (key, value) in
            (key, value)
        }.sorted { $0.0 < $1.0 }
    }
    
    func fetchCandleData(symbol: String, timeframe: String, completion: @escaping ([CandleData]) -> Void) {
        generateMockChartData(basePrice: 100, timeframe: timeframe, completion: completion)
    }
    
    func generateAIAnalysis(for stock: Stock, completion: @escaping (String) -> Void) {
        geminiAI.analyzeStock(stock) { analysis in
            completion(analysis)
        }
    }
    
    func generatePortfolioAnalysis(totalValue: Double, gainLoss: Double, stockCount: Int, completion: @escaping (String) -> Void) {
        geminiAI.analyzePortfolio(totalValue: totalValue, gainLoss: gainLoss, stockCount: stockCount) { analysis in
            completion(analysis)
        }
    }
    
    func getStockRecommendation(for stock: Stock, completion: @escaping (String) -> Void) {
        geminiAI.getStockRecommendation(stock) { recommendation in
            completion(recommendation)
        }
    }
    
    private func generateMockChartData(basePrice: Double, timeframe: String, completion: @escaping ([CandleData]) -> Void) {
        let dataPoints = 30
        let now = Date().timeIntervalSince1970
        var mockData: [CandleData] = []
        var currentPrice = basePrice
        
        for i in 0..<dataPoints {
            let timestamp = now - Double(dataPoints - i) * 3600
            let variation = Double.random(in: -0.03...0.03)
            let open = currentPrice
            let close = open * (1 + variation)
            let high = max(open, close) * (1 + Double.random(in: 0...0.02))
            let low = min(open, close) * (1 - Double.random(in: 0...0.02))
            let volume = Double.random(in: 1000000...10000000)
            
            mockData.append(CandleData(
                timestamp: timestamp,
                open: open,
                high: high,
                low: low,
                close: close,
                volume: volume
            ))
            
            currentPrice = close
        }
        
        DispatchQueue.main.async {
            completion(mockData)
        }
    }
}
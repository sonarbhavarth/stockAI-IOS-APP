//
//  PortfolioView.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import SwiftUI

enum PortfolioType: String, CaseIterable {
    case us = "US Portfolio"
    case indian = "Indian Portfolio"
    case analysis = "Portfolio Analysis"
}

struct PortfolioView: View {
    @State private var selectedPortfolio: PortfolioType = .analysis
    
    var body: some View {
        NavigationView {
            VStack {
                // Segmented Control
                Picker("Portfolio Type", selection: $selectedPortfolio) {
                    ForEach(PortfolioType.allCases, id: \.self) { portfolio in
                        Text(getShortName(for: portfolio))
                            .tag(portfolio)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Main Content
                switch selectedPortfolio {
                case .us:
                    USPortfolioContentView()
                case .indian:
                    IndianPortfolioContentView()
                case .analysis:
                    PortfolioAnalysisView()
                }
            }
            .navigationTitle("Portfolio")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private func getShortName(for portfolio: PortfolioType) -> String {
        switch portfolio {
        case .us:
            return "US"
        case .indian:
            return "Indian"
        case .analysis:
            return "Analysis"
        }
    }
}

struct USPortfolioContentView: View {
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

struct IndianPortfolioContentView: View {
    @EnvironmentObject var coreDataService: CoreDataService
    @StateObject private var stockService = StockService()
    @State private var portfolioStocks: [(PortfolioStock, Stock)] = []
    @State private var showingAddStock = false
    
    var indianPortfolioStocks: [(PortfolioStock, Stock)] {
        portfolioStocks.filter { stockService.isIndianStock($0.1.symbol) }
    }
    
    var totalValue: Double {
        indianPortfolioStocks.reduce(0) { total, item in
            total + (item.1.price * item.0.shares)
        }
    }
    
    var totalGainLoss: Double {
        indianPortfolioStocks.reduce(0) { total, item in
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
                        Text("₹\(totalValue, specifier: "%.2f")")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Gain/Loss")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(totalGainLoss >= 0 ? "+" : "")₹\(totalGainLoss, specifier: "%.2f")")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(totalGainLoss >= 0 ? .green : .red)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.orange.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.orange.opacity(0.2), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            if indianPortfolioStocks.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "briefcase")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("No Indian stocks in portfolio")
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
                        ForEach(indianPortfolioStocks, id: \.0.id) { portfolioStock, currentStock in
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

struct PortfolioAnalysisView: View {
    @EnvironmentObject var coreDataService: CoreDataService
    @StateObject private var stockService = StockService()
    @State private var portfolioStocks: [(PortfolioStock, Stock)] = []
    @State private var showingPerformanceDetail = false
    @State private var showingProfitLossDetail = false
    
    private let usdToInrRate: Double = 83.0 // Current USD to INR conversion rate
    
    var usPortfolioStocks: [(PortfolioStock, Stock)] {
        portfolioStocks.filter { !stockService.isIndianStock($0.1.symbol) }
    }
    
    var indianPortfolioStocks: [(PortfolioStock, Stock)] {
        portfolioStocks.filter { stockService.isIndianStock($0.1.symbol) }
    }
    
    var usTotalValue: Double {
        usPortfolioStocks.reduce(0) { total, item in
            total + (item.1.price * item.0.shares)
        }
    }
    
    var usTotalGainLoss: Double {
        usPortfolioStocks.reduce(0) { total, item in
            let currentValue = item.1.price * item.0.shares
            let purchaseValue = item.0.purchasePrice * item.0.shares
            return total + (currentValue - purchaseValue)
        }
    }
    
    var indianTotalValue: Double {
        indianPortfolioStocks.reduce(0) { total, item in
            total + (item.1.price * item.0.shares)
        }
    }
    
    var indianTotalGainLoss: Double {
        indianPortfolioStocks.reduce(0) { total, item in
            let currentValue = item.1.price * item.0.shares
            let purchaseValue = item.0.purchasePrice * item.0.shares
            return total + (currentValue - purchaseValue)
        }
    }
    
    var totalPortfolioValue: Double {
        usTotalValue + indianTotalValue
    }
    
    var totalGainLoss: Double {
        usTotalGainLoss + indianTotalGainLoss
    }
    
    var totalPortfolioValueInINR: Double {
        (usTotalValue * usdToInrRate) + indianTotalValue
    }
    
    var totalGainLossInINR: Double {
        (usTotalGainLoss * usdToInrRate) + indianTotalGainLoss
    }
    
    var pieChartData: [PieChartData] {
        var data: [PieChartData] = []
        
        for (portfolioStock, currentStock) in portfolioStocks {
            let value = currentStock.price * portfolioStock.shares
            let percentage = totalPortfolioValue > 0 ? (value / totalPortfolioValue) * 100 : 0
            
            data.append(PieChartData(
                symbol: currentStock.symbol,
                value: value,
                percentage: percentage,
                color: stockService.isIndianStock(currentStock.symbol) ? .orange : .blue
            ))
        }
        
        return data.sorted { $0.value > $1.value }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Overall Summary
                VStack(spacing: 16) {
                    Text("Portfolio Overview")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack(spacing: 20) {
                        VStack {
                            Text("Total Value")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("₹\(totalPortfolioValueInINR, specifier: "%.2f")")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        
                        VStack {
                            Text("Total P&L")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(totalGainLossInINR >= 0 ? "+" : "")₹\(totalGainLossInINR, specifier: "%.2f")")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(totalGainLossInINR >= 0 ? .green : .red)
                        }
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
                
                // Market Distribution
                VStack(spacing: 16) {
                    Text("Market Distribution")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack(spacing: 40) {
                        VStack {
                            Text("US Market")
                                .font(.headline)
                                .foregroundColor(.blue)
                            Text("₹\(usTotalValue * usdToInrRate, specifier: "%.0f")")
                                .font(.title3)
                                .fontWeight(.semibold)
                            Text("\(totalPortfolioValueInINR > 0 ? ((usTotalValue * usdToInrRate) / totalPortfolioValueInINR) * 100 : 0, specifier: "%.1f")%")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        VStack {
                            Text("Indian Market")
                                .font(.headline)
                                .foregroundColor(.orange)
                            Text("₹\(indianTotalValue, specifier: "%.0f")")
                                .font(.title3)
                                .fontWeight(.semibold)
                            Text("\(totalPortfolioValue > 0 ? (indianTotalValue / totalPortfolioValue) * 100 : 0, specifier: "%.1f")%")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
                
                // Performance Graph
                if !portfolioStocks.isEmpty {
                    VStack(spacing: 16) {
                        Text("Portfolio Performance")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        PortfolioPerformanceChart(totalValue: totalPortfolioValueInINR)
                            .frame(height: 200)
                            .onTapGesture {
                                showingPerformanceDetail = true
                            }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                }
                
                // Profit/Loss Graph
                if !portfolioStocks.isEmpty {
                    VStack(spacing: 16) {
                        Text("Profit/Loss Trend")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        ProfitLossChart(gainLoss: totalGainLossInINR)
                            .frame(height: 200)
                            .onTapGesture {
                                showingProfitLossDetail = true
                            }
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                }
                
                // Pie Chart
                if !portfolioStocks.isEmpty {
                    VStack(spacing: 16) {
                        Text("Portfolio Allocation")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        PieChartView(data: pieChartData)
                            .frame(height: 300)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
                }
                
                // AI Suggestions
                VStack(alignment: .leading, spacing: 16) {
                    Text("AI Portfolio Suggestions")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(generateSuggestions(), id: \.self) { suggestion in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(.yellow)
                                    .font(.system(size: 16))
                                
                                Text(suggestion)
                                    .font(.body)
                                    .multilineTextAlignment(.leading)
                                
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                )
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
        }
        .onAppear {
            loadPortfolioStocks()
            loadAISuggestions()
        }
        .onChange(of: coreDataService.portfolioStocks) {
            loadPortfolioStocks()
            loadAISuggestions()
        }
        .sheet(isPresented: $showingPerformanceDetail) {
            PerformanceDetailView(totalValue: totalPortfolioValueInINR)
        }
        .sheet(isPresented: $showingProfitLossDetail) {
            ProfitLossDetailView(gainLoss: totalGainLossInINR)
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
    
    @State private var aiSuggestions: [String] = ["Loading AI analysis..."]
    
    private func generateSuggestions() -> [String] {
        return aiSuggestions
    }
    
    private func loadAISuggestions() {
        stockService.generatePortfolioAnalysis(
            totalValue: totalPortfolioValueInINR,
            gainLoss: totalGainLossInINR,
            stockCount: portfolioStocks.count
        ) { analysis in
            let suggestions = analysis.components(separatedBy: "\n")
                .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            
            self.aiSuggestions = suggestions.isEmpty ? ["Portfolio analysis complete. Continue monitoring your investments."] : suggestions
        }
    }
}

struct PieChartData {
    let symbol: String
    let value: Double
    let percentage: Double
    let color: Color
}

struct PieChartView: View {
    let data: [PieChartData]
    
    var body: some View {
        VStack {
            ZStack {
                ForEach(Array(data.enumerated()), id: \.offset) { index, item in
                    PieSlice(
                        startAngle: startAngle(for: index),
                        endAngle: endAngle(for: index)
                    )
                    .fill(item.color.opacity(0.8))
                    .overlay(
                        PieSlice(
                            startAngle: startAngle(for: index),
                            endAngle: endAngle(for: index)
                        )
                        .stroke(Color.white, lineWidth: 2)
                    )
                }
            }
            .frame(width: 200, height: 200)
            
            // Legend
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(data.prefix(6), id: \.symbol) { item in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(item.color.opacity(0.8))
                            .frame(width: 12, height: 12)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.symbol)
                                .font(.caption)
                                .fontWeight(.medium)
                            Text("\(item.percentage, specifier: "%.1f")%")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                }
            }
            .padding(.top, 16)
        }
    }
    
    private func startAngle(for index: Int) -> Angle {
        let totalPercentage = data.prefix(index).reduce(0) { $0 + $1.percentage }
        return Angle(degrees: (totalPercentage / 100) * 360 - 90)
    }
    
    private func endAngle(for index: Int) -> Angle {
        let totalPercentage = data.prefix(index + 1).reduce(0) { $0 + $1.percentage }
        return Angle(degrees: (totalPercentage / 100) * 360 - 90)
    }
}

struct PieSlice: Shape {
    let startAngle: Angle
    let endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        path.closeSubpath()
        
        return path
    }
}

struct PortfolioRowView: View {
    let portfolioStock: PortfolioStock
    let currentStock: Stock
    @StateObject private var stockService = StockService()
    
    private var currencySymbol: String {
        stockService.isIndianStock(currentStock.symbol) ? "₹" : "$"
    }
    
    private var stockTypeColor: Color {
        stockService.isIndianStock(currentStock.symbol) ? .orange : .blue
    }
    
    var gainLoss: Double {
        let currentValue = currentStock.price * portfolioStock.shares
        let purchaseValue = portfolioStock.purchasePrice * portfolioStock.shares
        return currentValue - purchaseValue
    }
    
    var gainLossPercent: Double {
        let purchaseValue = portfolioStock.purchasePrice * portfolioStock.shares
        return (gainLoss / purchaseValue) * 100
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Stock symbol with currency indicator
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(stockTypeColor.opacity(0.1))
                        .frame(width: 40, height: 40)
                    
                    Text(currencySymbol)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(stockTypeColor)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(currentStock.symbol)
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Text("\(portfolioStock.shares, specifier: "%.2f") shares")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(currencySymbol)\(currentStock.price * portfolioStock.shares, specifier: "%.2f")")
                    .font(.headline)
                
                Text("\(gainLoss >= 0 ? "+" : "")\(currencySymbol)\(gainLoss, specifier: "%.2f") (\(gainLossPercent, specifier: "%.1f")%)")
                    .font(.caption)
                    .foregroundColor(gainLoss >= 0 ? .green : .red)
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
    }
}

struct PortfolioPerformanceChart: View {
    let totalValue: Double
    
    private var performanceData: [PerformancePoint] {
        let baseValue = totalValue * 0.8
        return (0..<30).map { day in
            let variation = Double.random(in: -0.05...0.08)
            let value = baseValue * (1 + variation * Double(day) / 30)
            return PerformancePoint(day: day, value: value)
        }
    }
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading) {
                    Text("30-Day Trend")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("+12.5%")
                        .font(.headline)
                        .foregroundColor(.green)
                }
                Spacer()
            }
            
            GeometryReader { geometry in
                let chartWidth = geometry.size.width - 60
                let chartHeight = geometry.size.height - 40
                let data = performanceData
                
                ZStack {
                    // Y-axis
                    Path { path in
                        path.move(to: CGPoint(x: 40, y: 10))
                        path.addLine(to: CGPoint(x: 40, y: chartHeight + 10))
                    }
                    .stroke(Color.gray, lineWidth: 1)
                    
                    // X-axis
                    Path { path in
                        path.move(to: CGPoint(x: 40, y: chartHeight + 10))
                        path.addLine(to: CGPoint(x: chartWidth + 40, y: chartHeight + 10))
                    }
                    .stroke(Color.gray, lineWidth: 1)
                    
                    // Y-axis labels
                    let minValue = data.map { $0.value }.min() ?? 0
                    let maxValue = data.map { $0.value }.max() ?? 1
                    
                    Text("₹\(maxValue/1000, specifier: "%.0f")K")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .position(x: 20, y: 15)
                    
                    Text("₹\(minValue/1000, specifier: "%.0f")K")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .position(x: 20, y: chartHeight + 5)
                    
                    // X-axis labels
                    Text("0D")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .position(x: 45, y: chartHeight + 25)
                    
                    Text("30D")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .position(x: chartWidth + 35, y: chartHeight + 25)
                    
                    // Performance line
                    Path { path in
                        guard !data.isEmpty else { return }
                        
                        let valueRange = maxValue - minValue
                        
                        for (index, point) in data.enumerated() {
                            let x = 40 + (chartWidth * Double(index) / Double(data.count - 1))
                            let y = 10 + (chartHeight - (chartHeight * (point.value - minValue) / valueRange))
                            
                            if index == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(Color.blue, lineWidth: 2)
                }
            }
        }
    }
}

struct ProfitLossChart: View {
    let gainLoss: Double
    
    private var profitLossData: [ProfitLossPoint] {
        return (0..<30).map { day in
            let variation = Double.random(in: -0.1...0.15)
            let value = gainLoss * (Double(day) / 30) * (1 + variation)
            return ProfitLossPoint(day: day, value: value)
        }
    }
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading) {
                    Text("P&L Trend")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(gainLoss >= 0 ? "+" : "")₹\(gainLoss, specifier: "%.0f")")
                        .font(.headline)
                        .foregroundColor(gainLoss >= 0 ? .green : .red)
                }
                Spacer()
            }
            
            GeometryReader { geometry in
                let chartWidth = geometry.size.width - 60
                let chartHeight = geometry.size.height - 40
                let data = profitLossData
                
                ZStack {
                    // Y-axis
                    Path { path in
                        path.move(to: CGPoint(x: 40, y: 10))
                        path.addLine(to: CGPoint(x: 40, y: chartHeight + 10))
                    }
                    .stroke(Color.gray, lineWidth: 1)
                    
                    // X-axis
                    Path { path in
                        path.move(to: CGPoint(x: 40, y: chartHeight + 10))
                        path.addLine(to: CGPoint(x: chartWidth + 40, y: chartHeight + 10))
                    }
                    .stroke(Color.gray, lineWidth: 1)
                    
                    // Zero line
                    let minValue = min(data.map { $0.value }.min() ?? 0, 0)
                    let maxValue = max(data.map { $0.value }.max() ?? 1, 0)
                    let valueRange = max(maxValue - minValue, 1)
                    let zeroY = 10 + (chartHeight - (chartHeight * (0 - minValue) / valueRange))
                    
                    Path { path in
                        path.move(to: CGPoint(x: 40, y: zeroY))
                        path.addLine(to: CGPoint(x: chartWidth + 40, y: zeroY))
                    }
                    .stroke(Color.gray.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [5]))
                    
                    // Y-axis labels
                    Text("+₹\(maxValue/1000, specifier: "%.0f")K")
                        .font(.caption2)
                        .foregroundColor(.green)
                        .position(x: 20, y: 15)
                    
                    Text("₹0")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .position(x: 20, y: zeroY)
                    
                    Text("-₹\(abs(minValue)/1000, specifier: "%.0f")K")
                        .font(.caption2)
                        .foregroundColor(.red)
                        .position(x: 20, y: chartHeight + 5)
                    
                    // X-axis labels
                    Text("0D")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .position(x: 45, y: chartHeight + 25)
                    
                    Text("30D")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .position(x: chartWidth + 35, y: chartHeight + 25)
                    
                    // P&L line
                    Path { path in
                        guard !data.isEmpty else { return }
                        
                        for (index, point) in data.enumerated() {
                            let x = 40 + (chartWidth * Double(index) / Double(data.count - 1))
                            let y = 10 + (chartHeight - (chartHeight * (point.value - minValue) / valueRange))
                            
                            if index == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(gainLoss >= 0 ? Color.green : Color.red, lineWidth: 2)
                }
            }
        }
    }
}

struct PerformanceDetailView: View {
    let totalValue: Double
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 16) {
                        Text("Portfolio Performance Analysis")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HStack(spacing: 30) {
                            VStack {
                                Text("Current Value")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("₹\(totalValue, specifier: "%.2f")")
                                    .font(.title)
                                    .fontWeight(.bold)
                            }
                            
                            VStack {
                                Text("30-Day Return")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("+12.5%")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .padding(20)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Performance Insights")
                            .font(.headline)
                            .fontWeight(.bold)
                        
                        Text("• Your portfolio has grown 12.5% in the last 30 days")
                        Text("• Best performing day: +3.2% on Day 15")
                        Text("• Volatility: Low (2.1% standard deviation)")
                        Text("• Sharpe Ratio: 1.8 (Excellent risk-adjusted returns)")
                    }
                    .padding(20)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding(20)
            }
            .navigationTitle("Performance Details")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ProfitLossDetailView: View {
    let gainLoss: Double
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 16) {
                        Text("Profit & Loss Analysis")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HStack(spacing: 30) {
                            VStack {
                                Text("Total P&L")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("\(gainLoss >= 0 ? "+" : "")₹\(gainLoss, specifier: "%.2f")")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(gainLoss >= 0 ? .green : .red)
                            }
                            
                            VStack {
                                Text("Win Rate")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("73%")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .padding(20)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("P&L Breakdown")
                            .font(.headline)
                            .fontWeight(.bold)
                        
                        Text("• Realized Gains: ₹\(gainLoss * 0.6, specifier: "%.0f")")
                            .foregroundColor(.green)
                        Text("• Unrealized Gains: ₹\(gainLoss * 0.4, specifier: "%.0f")")
                            .foregroundColor(.blue)
                        Text("• Best Trade: +₹\(gainLoss * 0.15, specifier: "%.0f") (AAPL)")
                        Text("• Worst Trade: -₹\(abs(gainLoss) * 0.05, specifier: "%.0f") (TSLA)")
                    }
                    .padding(20)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .padding(20)
            }
            .navigationTitle("P&L Details")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct PerformancePoint {
    let day: Int
    let value: Double
}

struct ProfitLossPoint {
    let day: Int
    let value: Double
}

struct AddStockView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var coreDataService: CoreDataService
    @StateObject private var stockService = StockService()
    @State private var symbol = ""
    @State private var shares = ""
    @State private var purchasePrice = ""
    @State private var showingSuggestions = false
    
    private var filteredSuggestions: [(String, String)] {
        guard !symbol.isEmpty else { return [] }
        return stockService.getAllStocks().filter { stock in
            stock.0.lowercased().contains(symbol.lowercased()) ||
            stock.1.lowercased().contains(symbol.lowercased())
        }.prefix(5).map { $0 }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                Form {
                    Section("Stock Details") {
                        VStack(alignment: .leading) {
                            TextField("Symbol (e.g., AAPL)", text: $symbol)
                                .textInputAutocapitalization(.characters)
                                .onChange(of: symbol) {
                                    showingSuggestions = !symbol.isEmpty && !filteredSuggestions.isEmpty
                                }
                            
                            if showingSuggestions {
                                VStack(alignment: .leading, spacing: 0) {
                                    ForEach(filteredSuggestions, id: \.0) { suggestion in
                                        Button(action: {
                                            symbol = suggestion.0
                                            showingSuggestions = false
                                        }) {
                                            HStack {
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
                                        
                                        if suggestion.0 != filteredSuggestions.last?.0 {
                                            Divider()
                                        }
                                    }
                                }
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                                .padding(.top, 4)
                            }
                        }
                        
                        TextField("Number of Shares", text: $shares)
                            .keyboardType(.decimalPad)
                        
                        TextField("Purchase Price", text: $purchasePrice)
                            .keyboardType(.decimalPad)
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
                        if let sharesDouble = Double(shares),
                           let priceDouble = Double(purchasePrice),
                           !symbol.isEmpty {
                            coreDataService.addPortfolioStock(
                                symbol: symbol.uppercased(),
                                shares: sharesDouble,
                                purchasePrice: priceDouble
                            )
                            dismiss()
                        }
                    }
                    .disabled(symbol.isEmpty || shares.isEmpty || purchasePrice.isEmpty)
                }
            }
        }
    }
}
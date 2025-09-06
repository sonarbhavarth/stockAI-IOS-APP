//
//  GeminiAIService.swift
//  stock
//
//  Created by bhavarth on 02/09/25.
//

import Foundation

class GeminiAIService: ObservableObject {
    private let apiKey = "YOUR_GEMINI_API_KEY_HERE"
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent"
    
    func analyzeStock(_ stock: Stock, completion: @escaping (String) -> Void) {
        let prompt = """
        You are a friendly financial advisor. Analyze this stock and provide a clear BUY/SELL/HOLD recommendation:
        
        Stock: \(stock.symbol) - \(stock.name)
        Current Price: \(stock.price)
        Today's Change: \(stock.change) (\(stock.changePercent)%)
        
        IMPORTANT: Start your response with one of these indicators:
        🟢 BUY - if you recommend buying
        🟡 HOLD - if you recommend holding
        🔴 SELL - if you recommend selling
        
        Then provide:
        📊 What's happening: Explain the price movement in simple words
        💡 Why this recommendation: Clear reason for your BUY/SELL/HOLD advice
        ⚠️ Risk level: Low/Medium/High with explanation
        🎯 What to watch: Key things to monitor
        
        Use simple language and be encouraging. Make the recommendation very clear.
        """
        
        generateContent(prompt: prompt, completion: completion)
    }
    
    func analyzePortfolio(totalValue: Double, gainLoss: Double, stockCount: Int, completion: @escaping (String) -> Void) {
        let prompt = """
        You are a helpful financial coach. Review this portfolio in simple, encouraging terms:
        
        Portfolio Value: ₹\(totalValue)
        Profit/Loss: ₹\(gainLoss)
        Number of Stocks: \(stockCount)
        
        Please provide:
        📈 How am I doing: Simple performance summary
        🎯 What's good: Positive aspects of the portfolio
        ⚡ What to improve: Easy suggestions to make it better
        💰 Next steps: 2-3 simple actions to take
        
        Use encouraging language, avoid complex terms, and give practical advice a beginner can follow. Format with emojis and bullet points.
        """
        
        generateContent(prompt: prompt, completion: completion)
    }
    
    func getStockRecommendation(_ stock: Stock, completion: @escaping (String) -> Void) {
        let prompt = """
        Analyze this stock and give me ONLY one word recommendation:
        
        Stock: \(stock.symbol) - \(stock.name)
        Current Price: \(stock.price)
        Change: \(stock.change) (\(stock.changePercent)%)
        
        Respond with ONLY one of these words: BUY, HOLD, or SELL
        """
        
        generateContent(prompt: prompt) { response in
            let recommendation = response.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            if ["BUY", "HOLD", "SELL"].contains(recommendation) {
                completion(recommendation)
            } else {
                // Fallback based on stock performance
                if stock.changePercent > 5 {
                    completion("SELL")
                } else if stock.changePercent < -5 {
                    completion("BUY")
                } else {
                    completion("HOLD")
                }
            }
        }
    }
    
    func generateMarketInsights(completion: @escaping (String) -> Void) {
        let prompt = """
        Provide current market insights and investment recommendations for Indian and US markets:
        
        1. Market sentiment analysis
        2. Sector recommendations
        3. Risk factors to watch
        4. Investment opportunities
        5. Economic indicators impact
        
        Focus on actionable insights for retail investors.
        """
        
        generateContent(prompt: prompt, completion: completion)
    }
    
    private func generateContent(prompt: String, completion: @escaping (String) -> Void) {
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)") else {
            completion("Error: Invalid API URL")
            return
        }
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ]
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            completion("Error: Failed to encode request")
            return
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion("Network error: \(error.localizedDescription)")
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion("Error: No data received")
                }
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    // Check for API errors first
                    if let error = json["error"] as? [String: Any],
                       let message = error["message"] as? String {
                        DispatchQueue.main.async {
                            completion("API Error: \(message)")
                        }
                        return
                    }
                    
                    // Parse successful response
                    if let candidates = json["candidates"] as? [[String: Any]],
                       let firstCandidate = candidates.first,
                       let content = firstCandidate["content"] as? [String: Any],
                       let parts = content["parts"] as? [[String: Any]],
                       let firstPart = parts.first,
                       let text = firstPart["text"] as? String {
                        
                        DispatchQueue.main.async {
                            completion(text)
                        }
                    } else {
                        // Fallback to mock analysis if API fails
                        DispatchQueue.main.async {
                            completion(self.generateMockAnalysis(prompt: prompt))
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(self.generateMockAnalysis(prompt: prompt))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(self.generateMockAnalysis(prompt: prompt))
                }
            }
        }.resume()
    }
    
    private func generateMockAnalysis(prompt: String) -> String {
        if prompt.contains("ONLY one word") {
            return "HOLD"
        } else if prompt.contains("Stock:") {
            return "🟡 HOLD\n\n📊 **What's Happening**\nThe stock is moving steadily with normal ups and downs. Nothing to worry about!\n\n💡 **Why This Recommendation**\nHOLD - Keep your shares for now. The stock is stable and worth keeping for long-term growth.\n\n⚠️ **Risk Level**\nMedium Risk - This stock is fairly safe but can still go up and down.\n\n🎯 **What to Watch**\n• Check the price weekly\n• Look for any company news\n• Don't panic on small drops"
        } else if prompt.contains("Portfolio") {
            return "📈 **How You're Doing**\nYour portfolio is performing well! You're on the right track with your investments.\n\n🎯 **What's Good**\n• Nice mix of different stocks\n• Steady growth over time\n• Good for long-term wealth building\n\n⚡ **What to Improve**\n• Consider adding 1-2 more sectors\n• Review your holdings every 3 months\n\n💰 **Next Steps**\n• Keep investing regularly\n• Don't check prices daily\n• Stay patient for long-term gains"
        } else {
            return "📊 **Market Update**\nMarkets are mixed right now - some stocks up, some down. This is totally normal!\n\n🎯 **Good Opportunities**\n• Technology stocks looking strong\n• Healthcare sector showing growth\n\n⚠️ **Things to Watch**\n• Interest rate changes\n• Global economic news\n\n💡 **My Advice**\n• Don't try to time the market\n• Keep investing regularly\n• Focus on quality companies"
        }
    }
}
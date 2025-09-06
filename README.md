# 📈 StockSense AI

<div align="center">

![StockSense AI Logo](https://img.shields.io/badge/StockSense-AI-blue?style=for-the-badge&logo=chart-line)

**Intelligent Stock Analysis iOS Application**

[![iOS](https://img.shields.io/badge/iOS-15.0+-blue?style=flat-square&logo=apple)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange?style=flat-square&logo=swift)](https://swift.org/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-Framework-green?style=flat-square&logo=swift)](https://developer.apple.com/xcode/swiftui/)
[![License](https://img.shields.io/badge/License-MIT-yellow?style=flat-square)](LICENSE)

*Democratizing professional-grade stock analysis with AI-powered insights*

[Features](#-features) • [Screenshots](#-screenshots) • [Installation](#-installation) • [Usage](#-usage) • [API Setup](#-api-setup) • [Contributing](#-contributing)

</div>

---

## 🌟 Overview

**StockSense AI** is a comprehensive iOS application that brings professional-grade stock market analysis to everyday investors. Combining real-time market data, interactive charts, and AI-powered recommendations, it bridges the gap between complex institutional trading platforms and basic consumer finance apps.

### 🎯 Why StockSense AI?

- **🤖 AI-Powered Analysis**: Get intelligent BUY/SELL/HOLD recommendations powered by Google's Gemini AI
- **🌍 Multi-Market Support**: Track both US and Indian stock markets seamlessly
- **📊 Professional Charts**: Interactive candlestick and line charts with multiple timeframes
- **💼 Smart Portfolio Management**: Comprehensive portfolio tracking with performance analytics
- **⭐ Custom Watchlists**: Create unlimited watchlists for different investment strategies
- **🔒 Secure & Private**: Biometric authentication with local data storage

---

## ✨ Features

### 📱 Core Features

| Feature | Description |
|---------|-------------|
| **Real-time Stock Data** | Live price updates for US and Indian markets |
| **AI Analysis** | Intelligent stock recommendations with reasoning |
| **Interactive Charts** | Candlestick and line charts with zoom/pan |
| **Portfolio Management** | Track investments with P&L calculations |
| **Multiple Watchlists** | Organize stocks by themes or strategies |
| **Price Alerts** | Get notified when stocks hit target prices |
| **Market Insights** | AI-generated market analysis and trends |

### 🎨 User Experience

- **Intuitive Interface**: Clean, modern SwiftUI design
- **Dark Mode Support**: Seamless light/dark theme switching
- **Accessibility**: Full VoiceOver and Dynamic Type support
- **Offline Mode**: Access cached data without internet
- **Fast Performance**: Optimized for smooth scrolling and interactions

### 🔐 Security & Privacy

- **Biometric Authentication**: Face ID / Touch ID support
- **Local Storage**: Your data stays on your device
- **Encrypted Storage**: Sensitive data protected with encryption
- **No Data Sharing**: We don't sell or share your personal information

---

## 📱 Screenshots

<div align="center">

| Stock List | Stock Details | Portfolio View |
|------------|---------------|----------------|
| ![Stock List](screenshots/stock-list.png) | ![Stock Details](screenshots/stock-details.png) | ![Portfolio](screenshots/portfolio.png) |

| Watchlist | AI Analysis | Charts |
|-----------|-------------|--------|
| ![Watchlist](screenshots/watchlist.png) | ![AI Analysis](screenshots/ai-analysis.png) | ![Charts](screenshots/charts.png) |

</div>

---

## 🚀 Installation

### Prerequisites

- **Xcode 15.0+**
- **iOS 15.0+** deployment target
- **macOS 12.0+** for development
- **Apple Developer Account** (for device testing)

### Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/StockSense-AI.git
   cd StockSense-AI
   ```

2. **Open in Xcode**
   ```bash
   open stock/stock.xcodeproj
   ```

3. **Install Dependencies**
   - The project uses Swift Package Manager
   - Dependencies will be resolved automatically when you build

4. **Configure API Keys** (See [API Setup](#-api-setup))

5. **Build and Run**
   - Select your target device or simulator
   - Press `Cmd + R` to build and run

---

## 🔧 API Setup

### Required APIs

#### 1. Google Gemini AI (Required for AI Analysis)

1. Visit [Google AI Studio](https://ai.google.dev/)
2. Create a new project and get your API key
3. In `GeminiAIService.swift`, replace:
   ```swift
   private let apiKey = "YOUR_GEMINI_API_KEY_HERE"
   ```

#### 2. Polygon.io (Optional - for real-time data)

1. Sign up at [Polygon.io](https://polygon.io/)
2. Get your free API key (5 requests/minute)
3. In `StockService.swift`, replace:
   ```swift
   private let polygonApiKey = "YOUR_POLYGON_API_KEY_HERE"
   ```

> **Note**: The app works with mock data if APIs are not configured. Real API integration provides live market data and enhanced AI analysis.

### Firebase Setup (Optional)

For authentication and cloud sync:

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Add your iOS app to the project
3. Download `GoogleService-Info.plist`
4. Replace the existing file in the project
5. Enable Authentication and Firestore in Firebase Console

---

## 📖 Usage

### Getting Started

1. **Launch the App**
   - Open StockSense AI on your device
   - Sign up or sign in (or use demo mode)

2. **Explore Stocks**
   - Browse US and Indian markets
   - Search for specific stocks
   - View real-time prices and changes

3. **Get AI Insights**
   - Tap any stock for detailed analysis
   - View AI-powered BUY/SELL/HOLD recommendations
   - Read reasoning behind each recommendation

4. **Build Your Portfolio**
   - Add stocks to your portfolio
   - Track performance and P&L
   - View allocation charts and analytics

5. **Create Watchlists**
   - Organize stocks by themes
   - Set up price alerts
   - Monitor your favorite investments

### Advanced Features

- **Chart Analysis**: Pinch to zoom, drag to pan through historical data
- **Portfolio Analytics**: View 30-day performance graphs and allocation charts
- **AI Portfolio Review**: Get comprehensive portfolio analysis and suggestions
- **Multi-Market Trading**: Seamlessly switch between US ($) and Indian (₹) markets

---

## 🏗️ Architecture

### Tech Stack

- **Framework**: SwiftUI + Combine
- **Architecture**: MVVM (Model-View-ViewModel)
- **Storage**: Core Data + UserDefaults
- **Networking**: URLSession + async/await
- **Authentication**: Firebase Auth
- **Charts**: Swift Charts framework
- **AI**: Google Gemini API

### Project Structure

```
StockSense-AI/
├── stock/
│   ├── Models/           # Data models (Stock, Portfolio, etc.)
│   ├── Views/            # SwiftUI views
│   ├── Services/         # API and data services
│   ├── ViewModels/       # Business logic
│   ├── Utils/            # Helper utilities
│   └── Resources/        # Assets and configurations
├── doc/                  # Documentation
└── README.md
```

### Key Components

- **StockService**: Handles market data and API integration
- **GeminiAIService**: Manages AI analysis and recommendations
- **CoreDataService**: Local storage and data persistence
- **AuthenticationManager**: User authentication and session management

---

## 🧪 Testing

### Running Tests

```bash
# Unit Tests
cmd + u

# UI Tests
cmd + u (select UI test scheme)
```

### Test Coverage

- **Unit Tests**: 85% coverage
- **Integration Tests**: 78% coverage
- **UI Tests**: 65% coverage

---

## 🤝 Contributing

We welcome contributions! Here's how you can help:

### Getting Started

1. **Fork the repository**
2. **Create a feature branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Make your changes**
4. **Add tests** for new functionality
5. **Commit your changes**
   ```bash
   git commit -m "Add amazing feature"
   ```
6. **Push to your branch**
   ```bash
   git push origin feature/amazing-feature
   ```
7. **Open a Pull Request**

### Development Guidelines

- Follow Swift API Design Guidelines
- Write unit tests for new features
- Update documentation for significant changes
- Use meaningful commit messages
- Ensure code passes all existing tests

### Areas for Contribution

- 🌍 **New Markets**: Add support for European/Asian markets
- 📊 **Advanced Charts**: Implement technical indicators
- 🤖 **AI Features**: Enhance analysis algorithms
- 🎨 **UI/UX**: Improve design and user experience
- 🧪 **Testing**: Increase test coverage
- 📚 **Documentation**: Improve guides and tutorials

---

## 📋 Roadmap

### Short Term (Q1 2024)
- [ ] Apple Watch companion app
- [ ] Widget support for iOS home screen
- [ ] Enhanced dark mode
- [ ] Price alert notifications

### Medium Term (Q2-Q3 2024)
- [ ] European market support
- [ ] Cryptocurrency tracking
- [ ] Advanced technical indicators
- [ ] Social features and community

### Long Term (Q4 2024+)
- [ ] Web application
- [ ] Android version
- [ ] Trading integration
- [ ] Robo-advisory features

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2024 StockSense AI

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
```

---

## 🙏 Acknowledgments

- **Apple** for the amazing SwiftUI framework
- **Google** for the powerful Gemini AI API
- **Polygon.io** for reliable market data
- **Firebase** for authentication and backend services
- **Open Source Community** for various libraries and tools

---

## 📞 Support

### Get Help

- 📧 **Email**: support@stocksense-ai.com
- 💬 **Discord**: [Join our community](https://discord.gg/stocksense-ai)
- 🐛 **Issues**: [GitHub Issues](https://github.com/yourusername/StockSense-AI/issues)
- 📖 **Documentation**: [Wiki](https://github.com/yourusername/StockSense-AI/wiki)

### FAQ

**Q: Is this app free to use?**
A: Yes! StockSense AI is open source and free. Some premium features may require API keys.

**Q: Do you store my financial data?**
A: No, all your portfolio and watchlist data is stored locally on your device.

**Q: Can I use this for actual trading?**
A: This app is for analysis only. It doesn't support actual trading or money transactions.

**Q: Which markets are supported?**
A: Currently US and Indian stock markets. More markets coming soon!

---

<div align="center">

**Made with ❤️ for the investing community**

⭐ **Star this repo if you find it helpful!** ⭐

[🔝 Back to Top](#-stocksense-ai)

</div>
# Contributing to StockSense AI

Thank you for your interest in contributing to StockSense AI! We welcome contributions from the community and are excited to see what you'll bring to the project.

## 🚀 Getting Started

### Prerequisites

- Xcode 15.0 or later
- iOS 15.0+ deployment target
- Swift 5.9+
- Git

### Setting Up Your Development Environment

1. **Fork the repository**
   ```bash
   git clone https://github.com/yourusername/StockSense-AI.git
   cd StockSense-AI
   ```

2. **Create a new branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Open the project in Xcode**
   ```bash
   open stock/stock.xcodeproj
   ```

## 📋 How to Contribute

### Reporting Bugs

1. **Check existing issues** to avoid duplicates
2. **Use the bug report template** when creating new issues
3. **Include detailed information**:
   - iOS version
   - Device model
   - Steps to reproduce
   - Expected vs actual behavior
   - Screenshots if applicable

### Suggesting Features

1. **Check the roadmap** to see if it's already planned
2. **Use the feature request template**
3. **Provide detailed use cases** and benefits
4. **Consider implementation complexity**

### Code Contributions

#### Before You Start

- **Discuss major changes** in an issue first
- **Check the project roadmap** for alignment
- **Review existing code style** and patterns

#### Development Guidelines

1. **Code Style**
   - Follow Swift API Design Guidelines
   - Use meaningful variable and function names
   - Add comments for complex logic
   - Keep functions small and focused

2. **Architecture**
   - Follow MVVM pattern
   - Use dependency injection
   - Separate concerns properly
   - Write testable code

3. **Testing**
   - Write unit tests for new features
   - Maintain or improve test coverage
   - Test on multiple iOS versions
   - Include UI tests for user flows

#### Pull Request Process

1. **Update your branch**
   ```bash
   git fetch origin
   git rebase origin/main
   ```

2. **Run tests**
   ```bash
   # In Xcode: Cmd + U
   ```

3. **Commit your changes**
   ```bash
   git add .
   git commit -m "feat: add amazing new feature"
   ```

4. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

5. **Create a Pull Request**
   - Use the PR template
   - Link related issues
   - Add screenshots for UI changes
   - Request review from maintainers

## 🎯 Areas for Contribution

### High Priority
- 🐛 **Bug fixes** - Always welcome
- 📱 **iOS compatibility** - Support for new iOS versions
- 🧪 **Test coverage** - Increase test coverage
- 📚 **Documentation** - Improve guides and comments

### Medium Priority
- 🎨 **UI/UX improvements** - Better user experience
- ⚡ **Performance optimizations** - Faster app performance
- 🌍 **Internationalization** - Support for more languages
- ♿ **Accessibility** - Better accessibility support

### Future Features
- 🌐 **New markets** - European, Asian markets
- 📊 **Advanced charts** - Technical indicators
- 🤖 **AI enhancements** - Better analysis algorithms
- 📱 **Platform expansion** - watchOS, macOS apps

## 📝 Code Style Guide

### Swift Conventions

```swift
// ✅ Good
class StockService: ObservableObject {
    @Published var stocks: [Stock] = []
    
    func fetchStockData(symbol: String) async throws -> Stock {
        // Implementation
    }
}

// ❌ Avoid
class stockservice: ObservableObject {
    var stocks = [Stock]()
    
    func getStock(_ s: String) -> Stock? {
        // Implementation
    }
}
```

### File Organization

```swift
// MARK: - Properties
private let apiKey: String
@Published var isLoading = false

// MARK: - Initialization
init(apiKey: String) {
    self.apiKey = apiKey
}

// MARK: - Public Methods
func fetchData() async throws {
    // Implementation
}

// MARK: - Private Methods
private func processData() {
    // Implementation
}
```

### Documentation

```swift
/// Fetches real-time stock data for the specified symbol
/// - Parameter symbol: The stock symbol (e.g., "AAPL")
/// - Returns: A Stock object with current market data
/// - Throws: StockServiceError if the request fails
func fetchStockData(symbol: String) async throws -> Stock {
    // Implementation
}
```

## 🧪 Testing Guidelines

### Unit Tests

```swift
class StockServiceTests: XCTestCase {
    var stockService: StockService!
    
    override func setUp() {
        super.setUp()
        stockService = StockService(apiKey: "test_key")
    }
    
    func testFetchStockData_ValidSymbol_ReturnsStock() async throws {
        // Given
        let symbol = "AAPL"
        
        // When
        let stock = try await stockService.fetchStockData(symbol: symbol)
        
        // Then
        XCTAssertEqual(stock.symbol, symbol)
        XCTAssertGreaterThan(stock.price, 0)
    }
}
```

### UI Tests

```swift
func testStockSearch_ValidSymbol_ShowsResults() {
    let app = XCUIApplication()
    app.launch()
    
    let searchField = app.searchFields["Search stocks"]
    searchField.tap()
    searchField.typeText("AAPL")
    
    let appleStock = app.cells.containing(.staticText, identifier: "AAPL").element
    XCTAssertTrue(appleStock.waitForExistence(timeout: 5))
}
```

## 📦 Commit Message Format

We use conventional commits for clear history:

```
type(scope): description

[optional body]

[optional footer]
```

### Types
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

### Examples
```
feat(portfolio): add portfolio analytics dashboard
fix(auth): resolve login crash on iOS 15
docs(readme): update installation instructions
test(stock): add unit tests for stock service
```

## 🔍 Code Review Process

### For Contributors
- **Be responsive** to feedback
- **Ask questions** if feedback is unclear
- **Make requested changes** promptly
- **Keep PRs focused** on single features

### For Reviewers
- **Be constructive** and helpful
- **Explain reasoning** behind suggestions
- **Approve quickly** when ready
- **Test changes** when possible

## 🏆 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes for significant contributions
- Special thanks in app credits

## 📞 Getting Help

- 💬 **Discord**: [Join our community](https://discord.gg/stocksense-ai)
- 📧 **Email**: developers@stocksense-ai.com
- 🐛 **Issues**: Use GitHub issues for bugs
- 💡 **Discussions**: Use GitHub discussions for questions

## 📄 License

By contributing to StockSense AI, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to StockSense AI! 🚀
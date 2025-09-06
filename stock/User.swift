import Foundation

struct User: Identifiable, Codable {
    let id = UUID()
    var email: String
    var isActive: Bool
    var joinDate: Date
    
    init(email: String) {
        self.email = email
        self.isActive = true
        self.joinDate = Date()
    }
}
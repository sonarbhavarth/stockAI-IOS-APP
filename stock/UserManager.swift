import Foundation

class UserManager: ObservableObject {
    @Published var users: [User] = []
    
    init() {
        loadMockUsers()
    }
    
    private func loadMockUsers() {
        users = [
            User(email: "user1@example.com"),
            User(email: "user2@example.com"),
            User(email: "user3@example.com")
        ]
    }
    
    func toggleUserStatus(_ user: User) {
        if let index = users.firstIndex(where: { $0.id == user.id }) {
            users[index].isActive.toggle()
        }
    }
    
    func deleteUser(_ user: User) {
        users.removeAll { $0.id == user.id }
    }
}
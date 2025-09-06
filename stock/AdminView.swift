import SwiftUI

struct AdminView: View {
    @StateObject private var userManager = UserManager()
    
    var body: some View {
        NavigationView {
            List {
                ForEach(userManager.users) { user in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(user.email)
                                .font(.headline)
                            Text("Joined: \(user.joinDate, style: .date)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button(user.isActive ? "Active" : "Inactive") {
                            userManager.toggleUserStatus(user)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(user.isActive ? Color.green : Color.red)
                        .cornerRadius(8)
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        userManager.deleteUser(userManager.users[index])
                    }
                }
            }
            .navigationTitle("User Management")
        }
    }
}
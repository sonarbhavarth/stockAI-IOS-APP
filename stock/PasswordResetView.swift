import SwiftUI

struct PasswordResetView: View {
    @ObservedObject var authManager: AuthenticationManager
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "lock.shield")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("Password Reset Required")
                .font(.title)
                .fontWeight(.bold)
            
            Text("You're using the default password. Please set a new secure password.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            VStack(spacing: 15) {
                SecureField("New Password", text: $newPassword)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                SecureField("Confirm Password", text: $confirmPassword)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                Button("Update Password") {
                    updatePassword()
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(newPassword.isEmpty || confirmPassword.isEmpty ? Color.gray : Color.blue)
                .cornerRadius(10)
                .disabled(newPassword.isEmpty || confirmPassword.isEmpty)
            }
            .padding(.horizontal, 30)
            
            Spacer()
        }
        .padding(.top, 50)
        .alert("Password Update", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func updatePassword() {
        guard newPassword.count >= 6 else {
            showAlert("Password must be at least 6 characters")
            return
        }
        
        guard newPassword == confirmPassword else {
            showAlert("Passwords do not match")
            return
        }
        
        authManager.resetPassword(newPassword: newPassword) { result in
            switch result {
            case .success:
                // Password updated successfully - no alert needed, just proceed
                break
            case .failure(let error):
                showAlert(error.localizedDescription)
            }
        }
    }
    
    private func showAlert(_ message: String) {
        alertMessage = message
        showingAlert = true
    }
}
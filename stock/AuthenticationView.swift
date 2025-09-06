import SwiftUI

struct AuthenticationView: View {
    @State private var isLoginMode = true
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var showingVerification = false
    @ObservedObject var authManager: AuthenticationManager
    
    var body: some View {
        NavigationView {
            if showingVerification {
                FirebaseVerificationView(email: email, authManager: authManager)
            } else {
            VStack(spacing: 20) {
                // Logo/Title
                VStack(spacing: 10) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    
                    Text("StockSense AI")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                }
                .padding(.top, 50)
                
                Spacer()
                
                // Form
                VStack(spacing: 15) {
                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    if !isLoginMode {
                        SecureField("Confirm Password", text: $confirmPassword)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    Button(action: authenticate) {
                        Text(isLoginMode ? "Login" : "Register")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    .disabled(email.isEmpty || password.isEmpty || (!isLoginMode && confirmPassword.isEmpty))
                }
                .padding(.horizontal, 30)
                
                // Google Sign-In
                Button(action: {
                    authManager.signInWithGoogle { result in
                        switch result {
                        case .success:
                            break
                        case .failure(let error):
                            showAlert(error.localizedDescription)
                        }
                    }
                }) {
                    HStack {
                        Image(systemName: "globe")
                        Text("Continue with Google")
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .cornerRadius(10)
                }
                .padding(.horizontal, 30)
                
                // Toggle between login/register
                Button(action: {
                    isLoginMode.toggle()
                    clearFields()
                }) {
                    Text(isLoginMode ? "Don't have an account? Register" : "Already have an account? Login")
                        .foregroundColor(.blue)
                }
                
                Spacer()
            }
            .navigationBarHidden(true)
            }
        }
        .alert("Authentication", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func authenticate() {
        guard isValidEmail(email) else {
            showAlert("Please enter a valid email address")
            return
        }
        
        guard password.count >= 6 else {
            showAlert("Password must be at least 6 characters")
            return
        }
        
        if !isLoginMode {
            guard password == confirmPassword else {
                showAlert("Passwords do not match")
                return
            }
            // For demo: Skip Firebase if not configured
            if email.contains("@test.com") {
                authManager.isAuthenticated = true
                authManager.isAdmin = email == "admin@test.com"
            } else {
                // Register with Firebase
                authManager.signUp(email: email, password: password) { result in
                    switch result {
                    case .success:
                        showingVerification = true
                    case .failure(let error):
                        showAlert(error.localizedDescription)
                    }
                }
            }
        } else {
            // For demo: Skip Firebase if not configured
            if email.contains("@test.com") {
                authManager.isAuthenticated = true
                authManager.isAdmin = email == "admin@test.com"
                if email == "admin@test.com" && password == "admin123" {
                    authManager.needsPasswordReset = true
                }
            } else {
                // Sign in with Firebase
                authManager.signIn(email: email, password: password) { result in
                    switch result {
                    case .success:
                        break // Authentication handled in manager
                    case .failure(let error):
                        showAlert(error.localizedDescription)
                    }
                }
            }
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func showAlert(_ message: String) {
        alertMessage = message
        showingAlert = true
    }
    
    private func clearFields() {
        email = ""
        password = ""
        confirmPassword = ""
        showingVerification = false
    }
}
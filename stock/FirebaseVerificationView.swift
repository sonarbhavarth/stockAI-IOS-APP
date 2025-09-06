import SwiftUI

struct FirebaseVerificationView: View {
    let email: String
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isCheckingVerification = false
    @ObservedObject var authManager: AuthenticationManager
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "envelope.circle")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            Text("Verify Your Email")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("We've sent a verification link to:")
                .foregroundColor(.secondary)
            
            Text(email)
                .font(.headline)
                .foregroundColor(.blue)
            
            Text("Click the link in your email to verify your account, then tap 'Check Verification' below.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            Button("Check Verification") {
                checkVerification()
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .cornerRadius(10)
            .padding(.horizontal, 30)
            .disabled(isCheckingVerification)
            
            if isCheckingVerification {
                ProgressView("Checking...")
            }
            
            Button("Resend Email") {
                resendEmail()
            }
            .foregroundColor(.blue)
            
            Spacer()
        }
        .padding(.top, 50)
        .alert("Verification", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func checkVerification() {
        isCheckingVerification = true
        authManager.checkEmailVerification()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isCheckingVerification = false
            if !authManager.isAuthenticated {
                alertMessage = "Email not verified yet. Please check your email and click the verification link."
                showingAlert = true
            }
        }
    }
    
    private func resendEmail() {
        authManager.resendVerification { result in
            switch result {
            case .success:
                alertMessage = "Verification email sent!"
            case .failure(let error):
                alertMessage = error.localizedDescription
            }
            showingAlert = true
        }
    }
}
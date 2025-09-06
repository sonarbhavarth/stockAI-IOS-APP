import Foundation
import FirebaseAuth

class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isAdmin = false
    @Published var currentUser: FirebaseAuth.User?
    @Published var needsPasswordReset = false
    
    private let userDefaults = UserDefaults.standard
    private let adminPasswordResetKey = "adminPasswordReset"
    
    init() {
        checkAuthState()
    }
    
    private func checkAuthState() {
        if let user = Auth.auth().currentUser {
            isAuthenticated = user.isEmailVerified
            isAdmin = user.email == "admin@admin.com"
            currentUser = user
        }
    }
    
    func signUp(email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else {
                    self?.sendEmailVerification(completion: completion)
                }
            }
        }
    }
    
    func signIn(email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else if let user = result?.user {
                    if user.isEmailVerified {
                        self?.isAuthenticated = true
                        self?.isAdmin = email == "admin@admin.com"
                        self?.currentUser = user
                        
                        // Check if admin needs password reset
                        if email == "admin@admin.com" && password == "admin123" {
                            self?.needsPasswordReset = true
                        }
                        
                        completion(.success(()))
                    } else {
                        completion(.failure(NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "Please verify your email first"])))
                    }
                }
            }
        }
    }
    
    private func sendEmailVerification(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = Auth.auth().currentUser else {
            completion(.failure(NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "No user found"])))
            return
        }
        
        user.sendEmailVerification { error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Email verification error: \(error.localizedDescription)")
                    completion(.failure(error))
                } else {
                    print("Verification email sent to: \(user.email ?? "unknown")")
                    completion(.success(()))
                }
            }
        }
    }
    
    func resendVerification(completion: @escaping (Result<Void, Error>) -> Void) {
        sendEmailVerification(completion: completion)
    }
    
    func checkEmailVerification() {
        Auth.auth().currentUser?.reload { [weak self] error in
            DispatchQueue.main.async {
                if error == nil, let user = Auth.auth().currentUser, user.isEmailVerified {
                    self?.isAuthenticated = true
                    self?.isAdmin = user.email == "admin@admin.com"
                    self?.currentUser = user
                }
            }
        }
    }
    
    func logout() {
        try? Auth.auth().signOut()
        isAuthenticated = false
        isAdmin = false
        currentUser = nil
        needsPasswordReset = false
    }
    
    func resetPassword(newPassword: String, completion: @escaping (Result<Void, Error>) -> Void) {
        // For test accounts, just update the flag
        if currentUser?.email?.contains("@test.com") == true {
            DispatchQueue.main.async {
                self.needsPasswordReset = false
                completion(.success(()))
            }
            return
        }
        
        // For Firebase accounts
        currentUser?.updatePassword(to: newPassword) { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else {
                    self?.needsPasswordReset = false
                    completion(.success(()))
                }
            }
        }
    }
    
    func signInWithGoogle(completion: @escaping (Result<Void, Error>) -> Void) {
        // Simulate Google Sign-In for demo
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isAuthenticated = true
            self.isAdmin = false
            completion(.success(()))
        }
    }
}
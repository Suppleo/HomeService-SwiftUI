import Foundation
import GoogleSignIn
import SwiftUI

class GoogleSignInManager: ObservableObject {
    static let shared = GoogleSignInManager()
    @Published var isAuthenticated = false
    @Published var googleUser: GIDGoogleUser?
    @Published var errorMessage: String?
    
    // Check if a user is already authenticated
    func checkStatus() {
        if GIDSignIn.sharedInstance.hasPreviousSignIn() {
            GIDSignIn.sharedInstance.restorePreviousSignIn { user, error in
                self.handleSignInResult(user: user, error: error)
            }
        }
    }
    
    // Handle sign in
    func signIn(presentingViewController: UIViewController, completion: @escaping (GIDGoogleUser?) -> Void) {
        // Get client ID from GoogleService-Info.plist
        guard let clientID = Bundle.main.object(forInfoDictionaryKey: "GIDClientID") as? String else {
            self.errorMessage = "Google Sign In configuration error"
            completion(nil)
            return
        }
        
        // Configure Google Sign In
        let config = GIDConfiguration(clientID: clientID)
        
        // Sign in with proper API call for GoogleSignIn 7.0
        GIDSignIn.sharedInstance.signIn(
            withPresenting: presentingViewController) { [weak self] signInResult, error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    self?.isAuthenticated = false
                    completion(nil)
                    return
                }
                
                guard let user = signInResult?.user else {
                    self?.errorMessage = "Failed to get user"
                    self?.isAuthenticated = false
                    completion(nil)
                    return
                }
                
                self?.googleUser = user
                self?.isAuthenticated = true
                completion(user)
            }
    }
    
    // Sign out
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        self.isAuthenticated = false
        self.googleUser = nil
    }
    
    // Handle sign in result
    private func handleSignInResult(user: GIDGoogleUser?, error: Error?) {
        if let error = error {
            self.errorMessage = error.localizedDescription
            self.isAuthenticated = false
            return
        }
        
        if let user = user {
            self.googleUser = user
            self.isAuthenticated = true
        } else {
            self.isAuthenticated = false
        }
    }
}

// UIKit representable for SwiftUI integration
struct GoogleSignInButton: UIViewRepresentable {
    var action: () -> Void
    
    func makeUIView(context: Context) -> GIDSignInButton {
        let button = GIDSignInButton()
        button.style = .wide
        button.colorScheme = .light
        button.addTarget(context.coordinator, action: #selector(Coordinator.buttonTapped), for: .touchUpInside)
        return button
    }
    
    func updateUIView(_ uiView: GIDSignInButton, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }
    
    class Coordinator: NSObject {
        var action: () -> Void
        
        init(action: @escaping () -> Void) {
            self.action = action
        }
        
        @objc func buttonTapped() {
            action()
        }
    }
}

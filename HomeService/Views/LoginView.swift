import SwiftUI
import GoogleSignIn

struct Login: View {
    var body: some View {
        NavigationStack {
            LoginContent()
        }
    }
}

struct LoginContent: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var isLoggedIn: Bool = false
    @State private var errorMessage: String?
    @State private var isLoading: Bool = false
    @State private var navigateToRegister: Bool = false
    @State private var googleUserData: GoogleUserData?
    @StateObject private var googleSignInManager = GoogleSignInManager.shared
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                // Welcome Text
                VStack(alignment: .leading, spacing: 8) {
                    Text("Welcome Back")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Sign in to continue")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)
                
                // Email Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("Enter your email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.gray.opacity(0.1)))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.3), lineWidth: 1))
                }
                
                // Password Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Password")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        if isPasswordVisible {
                            TextField("Enter your password", text: $password)
                        } else {
                            SecureField("Enter your password", text: $password)
                        }
                        
                        Button(action: {
                            isPasswordVisible.toggle()
                        }) {
                            Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.gray.opacity(0.1)))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.3), lineWidth: 1))
                    
                    HStack {
                        Spacer()
                        NavigationLink(destination: ForgotPasswordView()) {
                            Text("Forgot Password?")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                }
                
                // Error Message
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                // Login Button
                Button(action: {
                    performLogin()
                }) {
                    HStack {
                        if isLoading {
                            ProgressView()
                        }
                        Text("Log In")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(10)
                    .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.top, 10)
                .disabled(isLoading)
                
                // OR Divider
                HStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 1)
                    
                    Text("OR")
                        .foregroundColor(.gray)
                        .padding(.horizontal, 8)
                    
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 1)
                }
                .padding(.vertical, 15)
                
                // Google Sign-In Button
                Button(action: {
                    signInWithGoogle()
                }) {
                    HStack {
                        Image("google_logo.png") // Make sure you add this image to your assets
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text("Sign in with Google")
                            .font(.headline)
                    }
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
                }
                
                // Register Navigation
                HStack(spacing: 4) {
                    Text("Don't have an account?")
                        .foregroundColor(.secondary)
                    
                    NavigationLink(destination: Register()) {
                        Text("Create Account")
                            .foregroundColor(.green)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 20)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Login")
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(isPresented: $isLoggedIn) {
                Main()
            }
            .sheet(isPresented: $navigateToRegister) {
                if let userData = googleUserData {
                    Register(prefilledEmail: userData.email, prefilledName: userData.name)
                } else {
                    Register()
                }
            }
        }
    }
    
    private func signInWithGoogle() {
        guard let rootViewController = UIApplication.shared.windows.first?.rootViewController else {
            errorMessage = "Cannot present Google Sign In"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        googleSignInManager.signIn(presentingViewController: rootViewController) { user in
            DispatchQueue.main.async {
                isLoading = false
                
                if let user = user, let profile = user.profile {
                    // Process Google sign-in result
                    let email = profile.email
                    let name = profile.name
                    
                    // Check if user exists in your system
                    checkUserExists(email: email, name: name)
                } else {
                    errorMessage = "Google sign-in failed"
                }
            }
        }
    }
    
    private func checkUserExists(email: String, name: String) {
        isLoading = true
        
        APIService.shared.request(endpoint: "Customers", method: "GET") { (result: Result<[Customer], Error>) in
            DispatchQueue.main.async {
                isLoading = false
                
                switch result {
                case .success(let customers):
                    // Check if email exists in customers
                    if let existingCustomer = customers.first(where: { $0.email.lowercased() == email.lowercased() }) {
                        // User exists, prefill email field
                        self.email = existingCustomer.email
                        self.errorMessage = "Account found! Please enter your password to continue."
                    } else {
                        // User doesn't exist, navigate to register page with prefilled data
                        self.googleUserData = GoogleUserData(email: email, name: name)
                        self.navigateToRegister = true
                    }
                    
                case .failure(let error):
                    self.errorMessage = "Error checking user: \(error.localizedDescription)"
                }
            }
        }
    }
    
    private func performLogin() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let loginRequest = LoginRequest(email: email, password: password)
        
        APIService.shared.request(endpoint: "Customers/login", method: "POST", body: loginRequest) { (result: Result<LoginResponse, Error>) in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    SessionManager.shared.userId = response.userId
                    UserDefaults.standard.set(response.userId, forKey: "userId")
                    UserDefaults.standard.set(response.fullName, forKey: "fullName")
                    UserDefaults.standard.set(response.email, forKey: "email")
                    UserDefaults.standard.set(response.phoneNumber, forKey: "phoneNumber")
                    
                    // Update location info
                    AddressManager.shared.updateAddressesFromAPI(response.locations)
                    
                    isLoggedIn = true
                case .failure(let error):
                    errorMessage = "Login failed: \(error.localizedDescription)"
                }
            }
        }
    }
}

// Helper struct to pass Google user data
struct GoogleUserData {
    let email: String
    let name: String
}

#Preview {
    Login()
}

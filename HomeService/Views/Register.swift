import SwiftUI

struct Register: View {
    var prefilledEmail: String?
    var prefilledName: String?
    
    var body: some View {
        NavigationStack {
            RegisterContent(prefilledEmail: prefilledEmail, prefilledName: prefilledName)
                .navigationTitle("Register")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        
                    }
                }
        }
    }
    
    init(prefilledEmail: String? = nil, prefilledName: String? = nil) {
        self.prefilledEmail = prefilledEmail
        self.prefilledName = prefilledName
    }
}

#Preview {
    Register()
}

struct RegisterContent: View {
    @State private var fullName: String = ""
    @State private var phoneNumber: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var dateOfBirth = Date()
    @State private var gender: String = "Other"
    @State private var idNumber: String = ""
    @State private var referralCode: String = ""
    @State private var agreedToTerms = false
    
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isGoogleSignUp: Bool = false
    
    let genderOptions = ["Male", "Female", "Other"]
    
    init(prefilledEmail: String? = nil, prefilledName: String? = nil) {
        _email = State(initialValue: prefilledEmail ?? "")
        _fullName = State(initialValue: prefilledName ?? "")
        _isGoogleSignUp = State(initialValue: prefilledEmail != nil)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Welcome to MONKEY5")
                    .font(.title)
                    .bold()
                
                if isGoogleSignUp {
                    Text("Complete your registration with Google")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                } else {
                    Text("Create an account to use our service")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                TextField("Full name", text: $fullName)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60)
                    .padding(.top, 20)
                
                TextField("Phone number", text: $phoneNumber)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60)
                    .keyboardType(.phonePad)
                
                TextField("Email", text: $email)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disabled(isGoogleSignUp) // Disable email field if coming from Google
                    .opacity(isGoogleSignUp ? 0.7 : 1)
                
                SecureField("Password", text: $password)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60)
                
                SecureField("Confirm password", text: $confirmPassword)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60)
                
                DatePicker("Date of Birth", selection: $dateOfBirth, displayedComponents: .date)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60)
                
                Picker("Gender", selection: $gender) {
                    ForEach(genderOptions, id: \.self) {
                        Text($0)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.top, 10)
                
                TextField("ID Number", text: $idNumber)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60)
                    .keyboardType(.numberPad)
                
                TextField("Referral code (if any)", text: $referralCode)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60)
                
                Toggle(isOn: $agreedToTerms) {
                    HStack {
                        Text("I agree with the")
                        Button("Terms & Policy") {
                            // Open terms
                        }
                        .foregroundColor(.green)
                    }
                }
                
                Button(action: {
                    registerUser()
                }) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(agreedToTerms ? Color.green : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    } else {
                        Text("Register")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(agreedToTerms ? Color.green : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }
                .disabled(!agreedToTerms || isLoading)
                .alert(isPresented: $showAlert) {
                    Alert(title: Text("Registration"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
                }
                
                Spacer()
            }
            .padding()
        }
        .onAppear {
            if isGoogleSignUp {
                // Let the user know they need to complete the registration
                alertMessage = "Please complete your profile details and set a password to finish registration."
                showAlert = true
            }
        }
    }
    
    func registerUser() {
        // Validate form data
        if fullName.isEmpty || email.isEmpty || password.isEmpty || phoneNumber.isEmpty || idNumber.isEmpty {
            alertMessage = "Please fill in all required fields"
            showAlert = true
            return
        }
        
        if password != confirmPassword {
            alertMessage = "Passwords do not match"
            showAlert = true
            return
        }
        
        isLoading = true
        
        // Create the customer object
        let customer: [String: Any] = [
            "fullName": fullName,
            "email": email,
            "password": password,
            "phoneNumber": phoneNumber,
            "dateOfBirth": ISO8601DateFormatter().string(from: dateOfBirth),
            "gender": gender,
            "idNumber": idNumber
        ]
        
        // Convert to JSON data
        guard let jsonData = try? JSONSerialization.data(withJSONObject: customer) else {
            isLoading = false
            alertMessage = "Error creating request data"
            showAlert = true
            return
        }
        
        // Create request
        let url = URL(string: "https://monkey5-backend.onrender.com/api/Customers")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        // Make API call
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isLoading = false
                
                if let error = error {
                    alertMessage = "Network error: \(error.localizedDescription)"
                    showAlert = true
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    alertMessage = "Invalid response"
                    showAlert = true
                    return
                }
                
                if httpResponse.statusCode >= 200 && httpResponse.statusCode < 300 {
                    // Success
                    alertMessage = "Registration successful!"
                    showAlert = true
                    
                    // Reset form
                    fullName = ""
                    email = ""
                    password = ""
                    confirmPassword = ""
                    phoneNumber = ""
                    idNumber = ""
                    referralCode = ""
                    dateOfBirth = Date()
                    gender = "Other"
                    agreedToTerms = false
                } else {
                    // API error
                    if let data = data, let errorResponse = String(data: data, encoding: .utf8) {
                        alertMessage = "Registration failed: \(errorResponse)"
                    } else {
                        alertMessage = "Registration failed with status code: \(httpResponse.statusCode)"
                    }
                    showAlert = true
                }
            }
        }.resume()
    }
}

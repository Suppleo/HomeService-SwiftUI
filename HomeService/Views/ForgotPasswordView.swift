import SwiftUI

struct ForgotPasswordView: View {
    enum ForgotPasswordStage {
        case phoneInput
        case verificationCode
        case newPassword
    }
    
    @Environment(\.presentationMode) var presentationMode
    
    @State private var phoneNumber: String = ""
    @State private var verificationCode: String = ""
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""
    @State private var currentStage: ForgotPasswordStage = .phoneInput
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    
    var body: some View {
            NavigationStack {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Forgot Password")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text(stageDescription)
                            .font(.system(size: 16))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)
                    
                    // Stage-specific content
                    switch currentStage {
                    case .phoneInput:
                        phoneInputStage
                    case .verificationCode:
                        verificationCodeStage
                    case .newPassword:
                        newPasswordStage
                    }
                    
                    Spacer()
                }
                .padding()
                .navigationBarBackButtonHidden(true)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            // Navigate back based on current stage
                            switch currentStage {
                            case .phoneInput:
                                // Go back to previous screen (Login)
                                presentationMode.wrappedValue.dismiss()
                            case .verificationCode:
                                currentStage = .phoneInput
                            case .newPassword:
                                currentStage = .verificationCode
                            }
                        }) {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.primary)
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
        }
    
    // Computed property for stage description
    private var stageDescription: String {
            switch currentStage {
            case .phoneInput:
                return "Enter your phone number to reset password"
            case .verificationCode:
                return "Enter verification code sent to \(phoneNumber)"
            case .newPassword:
                return "Create a new password"
            }
        }
    
    // Phone Input Stage
    private var phoneInputStage: some View {
            VStack(alignment: .leading, spacing: 8) {
                Text("Phone Number")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                TextField("Enter your phone number", text: $phoneNumber)
                    .keyboardType(.phonePad)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.1))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                
                Button(action: {
                    // Validate phone number and send verification code
                    currentStage = .verificationCode
                }) {
                    Text("Send Verification Code")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(10)
                        .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.top, 20)
            }
        }
    
    // Verification Code Stage
    private var verificationCodeStage: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Verification Code")
                .font(.caption)
                .foregroundColor(.secondary)
            
            TextField("Enter 6-digit code", text: $verificationCode)
                .keyboardType(.numberPad)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.gray.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            
            Button(action: {
                // Validate verification code
                currentStage = .newPassword
            }) {
                Text("Verify Code")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(10)
                    .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.top, 20)
            
            Button("Resend Code") {
                // Resend verification code logic
            }
            .foregroundColor(.green)
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
    
    // New Password Stage
    private var newPasswordStage: some View {
        VStack(alignment: .leading, spacing: 8) {
            // New Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("New Password")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack {
                    if isPasswordVisible {
                        TextField("Enter new password", text: $newPassword)
                    } else {
                        SecureField("Enter new password", text: $newPassword)
                    }
                    
                    Button(action: {
                        isPasswordVisible.toggle()
                    }) {
                        Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.gray.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            }
            
            // Confirm Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Confirm Password")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                HStack {
                    if isConfirmPasswordVisible {
                        TextField("Confirm new password", text: $confirmPassword)
                    } else {
                        SecureField("Confirm new password", text: $confirmPassword)
                    }
                    
                    Button(action: {
                        isConfirmPasswordVisible.toggle()
                    }) {
                        Image(systemName: isConfirmPasswordVisible ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.gray.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
            }
            .padding(.top, 10)
            
            Button(action: {
                // Validate and update password
                // Check if passwords match
                // Call backend to update password
            }) {
                Text("Reset Password")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(10)
                    .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.top, 20)
        }
    }
}


#Preview {
    ForgotPasswordView()
}

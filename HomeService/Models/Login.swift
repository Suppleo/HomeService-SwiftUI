import Foundation

/// Struct for Login Request
struct LoginRequest: Codable {
    let email: String
    let password: String
}

/// Struct for Login Response
struct LoginResponse: Codable {
    let id: String? // API có "$id"
    let locationId: String?
    var locations: [Location]
    let registrationDate: String?
    let userId: String
    let fullName: String
    let email: String
    let password: String?
    let passwordHash: String?
    let phoneNumber: String
    let dateOfBirth: String?
    let gender: String?
    let idNumber: String?
    let role: String
}
struct GoogleSignInResponse: Codable {
    let email: String
    let name: String
    let exists: Bool
}

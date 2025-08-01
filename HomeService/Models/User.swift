import Foundation

struct UserResponse: Codable {
    let success: Bool
    let message: String?
    let user: User?
}

struct User: Codable {
    let id: String?
    let locationId: String?
    let location: Location?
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


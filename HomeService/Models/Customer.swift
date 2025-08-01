import Foundation

struct RegisterResponse: Codable {
    let success: Bool
    let message: String?
    let customer: Customer?
}

struct Customer: Codable {
    let id: String? // API có "$id"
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

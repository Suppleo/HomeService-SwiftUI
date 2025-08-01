import Foundation

// model cho Location từ API Login
struct Location: Identifiable, Codable {
    var id: UUID { UUID(uuidString: locationId) ?? UUID() }
    var locationId: String
    var address: String
    var city: String
    var country: String
    var postalCode: String
    var customerId: String
}
// model cho việc tạo Location mới
struct CreateLocationRequest: Codable {
    var address: String
    var city: String
    var country: String
    var postalCode: String
    var customerId: String
}

struct CreateLocationResponse: Codable {
    var locationId: String
    var address: String
    var city: String
    var country: String
    var postalCode: String
    var customerId: String
}

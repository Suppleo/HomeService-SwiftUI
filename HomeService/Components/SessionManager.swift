import Foundation

// Định nghĩa mô hình thông tin người dùng
struct UserPF: Codable {
    var fullName: String
    var email: String
    var phoneNumber: String
}

class SessionManager {
    static let shared = SessionManager()
    private init() {}

    // MARK: - Keys
    private enum Keys {
        static let userId = "userId"
        static let fullName = "fullName"
        static let phoneNumber = "phoneNumber"
        static let email = "email"
        static let userProfile = "userProfile"
        static let location = "location"
        static let locationId = "locationId"
        
        // Key mới cho thông tin người dùng đầy đủ
    }

    // MARK: - Properties
    var userId: String? {
        get { UserDefaults.standard.string(forKey: Keys.userId) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.userId) }
    }

    var fullName: String? {
        get { UserDefaults.standard.string(forKey: Keys.fullName) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.fullName) }
    }
    var phoneNumeber: String? {
        get { UserDefaults.standard.string(forKey: Keys.phoneNumber) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.phoneNumber) }
    }
    
    var email: String? {
        get { UserDefaults.standard.string(forKey: Keys.email) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.email) }
    }
    var location: String? {
        get { UserDefaults.standard.string(forKey: Keys.location) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.location) }
    }
    var locationId: String? {
        get { UserDefaults.standard.string(forKey: Keys.locationId) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.locationId) }
    }
    
    var userProfile: UserPF? {
        get {
            // Lấy thông tin người dùng từ UserDefaults nếu có
            if let data = UserDefaults.standard.data(forKey: Keys.userProfile),
               let profile = try? JSONDecoder().decode(UserPF.self, from: data) {
                return profile
            }
            return nil
        }
        set {
            // Lưu thông tin người dùng vào UserDefaults
            if let profile = newValue {
                if let data = try? JSONEncoder().encode(profile) {
                    UserDefaults.standard.set(data, forKey: Keys.userProfile)
                }
            } else {
                // Nếu là nil thì xóa thông tin
                UserDefaults.standard.removeObject(forKey: Keys.userProfile)
            }
        }
    }

    var isLoggedIn: Bool {
        return userId != nil
    }

    // MARK: - Methods
    // Lưu thông tin người dùng cũ
    func saveSession(userId: String, fullName: String) {
        self.userId = userId
        self.fullName = fullName
    }

    // Lưu thông tin người dùng đầy đủ (UserPF)
    func saveSession(userProfile: UserPF) {
        self.userProfile = userProfile
        // Lưu thêm thông tin fullName vào UserDefaults nếu cần
        self.fullName = userProfile.fullName
    }

    // Xóa phiên đăng nhập
    func clearSession() {
        UserDefaults.standard.removeObject(forKey: Keys.userId)
        UserDefaults.standard.removeObject(forKey: Keys.fullName)
        UserDefaults.standard.removeObject(forKey: Keys.userProfile) // Xóa thông tin người dùng đầy đủ
    }
}

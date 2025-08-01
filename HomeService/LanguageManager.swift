import SwiftUI
import Combine

// MARK: - Enumeration cho các ngôn ngữ được hỗ trợ
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case vietnamese = "vi"
    
    var id: String { self.rawValue }
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .vietnamese: return "Tiếng Việt"
        }
    }
    
    var flagIcon: String {
        switch self {
        case .english: return "UK_flag.svg"
        case .vietnamese: return "vietnam_flag.svg"
        }
    }
}

// MARK: - Lớp quản lý ngôn ngữ
class LanguageManager: ObservableObject {
    @Published var currentLanguage: AppLanguage
    
    static let shared = LanguageManager()
    
    private init() {
        // Mặc định là tiếng Anh hoặc đọc từ UserDefaults nếu đã lưu
        if let savedLanguage = UserDefaults.standard.string(forKey: "app_language"),
           let language = AppLanguage(rawValue: savedLanguage) {
            currentLanguage = language
        } else {
            currentLanguage = .english
        }
    }
    
    func setLanguage(_ language: AppLanguage) {
        currentLanguage = language
        UserDefaults.standard.set(language.rawValue, forKey: "app_language")
    }
}

// MARK: - Lớp quản lý các chuỗi được dịch
struct AppStrings {
    static func localizedString(for key: String) -> String {
        let language = LanguageManager.shared.currentLanguage
        
        // Trả về chuỗi dựa trên ngôn ngữ hiện tại
        return translations[language.rawValue]?[key] ?? key
    }
    
    // Dictionary chứa tất cả các chuỗi đã dịch
    private static let translations: [String: [String: String]] = [
        "en": [
            // Account View
            "guest": "Guest",
            "edit_profile": "Edit profile",
            "pay": "Pay",
            "my_rewards": "My Rewards",
            "rewards": "Rewards",
            "get_referral_gifts": "Get Referral Gifts",
            "help": "Help",
            "settings": "Settings",
            "about_monkey5": "About MONKEY5",
            "log_out": "Log Out",
            
            // Settings View
            "country_territory": "The country/Territory",
            "language": "Language",
            
            // Home View
            "hi": "Hi",
            "service_info": "Explore the whole range of home services we are offering today!",
            "points": "Points",
            "service": "Service",
            "cleaning": "Cleaning",
            "child_care": "Child Care",
            "home_cooking": "Home Cooking",
            "more": "More ...",
            "unsupported_alert_title": "Notification",
            "unsupported_alert_message": "This service is not yet supported in your area",
            "close": "Close",
            
            // Zalopay Promo
            "house": "House",
            "march_is_gentle": "March is gentle",
            "light_wallet_clean_house": "Light wallet, clean house",
            "with": "With",
            "enter_code": "Enter code",
            "off": "OFF",
            
            // Voucher
            "voucher": "Voucher",
            "maximum": "Maximum 120,000VND for bills from 300,000VND at Fahasa",
            "watch": "Watch"
        ],
        "vi": [
            // Account View
            "guest": "Khách",
            "edit_profile": "Chỉnh sửa hồ sơ",
            "pay": "Thanh toán",
            "my_rewards": "Phần thưởng của tôi",
            "rewards": "Phần thưởng",
            "get_referral_gifts": "Nhận quà giới thiệu",
            "help": "Trợ giúp",
            "settings": "Cài đặt",
            "about_monkey5": "Về MONKEY5",
            "log_out": "Đăng xuất",
            
            // Settings View
            "country_territory": "Quốc gia/Vùng lãnh thổ",
            "language": "Ngôn ngữ",
            
            // Home View
            "hi": "Xin chào",
            "service_info": "Khám phá toàn bộ các dịch vụ tại nhà mà chúng tôi đang cung cấp ngày hôm nay!",
            "points": "Điểm",
            "service": "Dịch vụ",
            "cleaning": "Dọn dẹp",
            "child_care": "Chăm sóc trẻ",
            "home_cooking": "Nấu ăn tại nhà",
            "more": "Xem thêm ...",
            "unsupported_alert_title": "Thông báo",
            "unsupported_alert_message": "Dịch vụ chưa hỗ trợ tại khu vực của bạn",
            "close": "Đóng",
            
            // Zalopay Promo
            "house": "Nhà",
            "march_is_gentle": "Tháng Ba dịu dàng",
            "light_wallet_clean_house": "Ví nhẹ, nhà sạch",
            "with": "Với",
            "enter_code": "Nhập mã",
            "off": "GIẢM",
            
            // Voucher
            "voucher": "Voucher",
            "maximum": "Tối đa 120.000VND cho hóa đơn từ 300.000VND tại Fahasa",
            "watch": "Đồng hồ"
        ]
    ]
}

// MARK: - Extension giúp dịch chuỗi dễ dàng
extension String {
    var localized: String {
        return AppStrings.localizedString(for: self)
    }
}

// MARK: - View chọn ngôn ngữ
struct LanguageSelectionView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var languageManager = LanguageManager.shared
    
    var body: some View {
        NavigationView {
            List {
                ForEach(AppLanguage.allCases) { language in
                    Button(action: {
                        languageManager.setLanguage(language)
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Image(language.flagIcon)
                                .resizable()
                                .frame(width: 34, height: 22)
                            
                            Text(language.displayName)
                                .font(.system(size: 18))
                            
                            Spacer()
                            
                            if languageManager.currentLanguage == language {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .foregroundColor(.black)
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationBarTitle("language".localized, displayMode: .inline)
            .navigationBarItems(leading: Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.black)
                    .font(.system(size: 18, weight: .semibold))
            })
        }
    }
}

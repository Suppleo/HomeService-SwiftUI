import Foundation
import SwiftUI

// Enum để định nghĩa các phương thức thanh toán
enum PaymentMethod: String, CaseIterable {
    case cash = "Cash" // và cash
    case visaMaster = "Visa/Master Card"
    case bPay = "bPay"
    case momo = "Momo" // mỗi cái này
    case zalopay = "Zalopay"
    case shopeePay = "ShopeePay"
    case vnpay = "VNPAY"
    case vietQR = "VietQR"
    case kredivo = "Pay later/Installment with Kredivo"
    
    // Lấy icon tương ứng với từng phương thức
    var icon: String {
        switch self {
        case .cash: return "dollarsign.circle"
        case .visaMaster: return "creditcard"
        case .bPay: return "b.circle.fill"
        case .momo: return "m.circle.fill"
        case .zalopay: return "z.circle.fill"
        case .shopeePay: return "s.circle.fill"
        case .vnpay: return "v.circle.fill"
        case .vietQR: return "qrcode"
        case .kredivo: return "dollarsign.arrow.circlepath"
        }
    }
}

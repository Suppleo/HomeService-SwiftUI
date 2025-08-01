import SwiftUI
import Combine

class ChildCareModel: ObservableObject {
    // ChildCareView selections
    @Published var childCount: Int = 0
    @Published var selectedDuration: String = ""
    @Published var selectedAddress: Address?
    
    // WorkingTimeView selections (similar to CleaningServiceModel)
    @Published var selectedDate = Date()
    @Published var selectedTime = Date()
    @Published var isWeeklyScheduleEnabled = false
    @Published var noteText = ""
    
    // Computed property for calculated price
    var calculatedPrice: String {
        guard !selectedDuration.isEmpty else { return "0 VND" }
        
        let basePriceString = PricingConfig.options[selectedDuration] ?? "0 đ"
        return PricingConfig.calculatePrice(
            basePriceString: basePriceString,
            childCount: childCount,
            duration: selectedDuration
        )
    }
    
    // Computed properties for display in ConfirmAndPayView
    var formattedWorkingTime: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, MM/dd/yyyy"
        let dayAndDate = dateFormatter.string(from: selectedDate)
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "hh:mm a"
        let time = timeFormatter.string(from: selectedTime)
        
        return "\(dayAndDate) - \(time)"
    }
    
    var formattedDuration: String {
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "hh:mm a"
        
        let startTime = timeFormatter.string(from: selectedTime)
        
        // Calculate end time based on duration
        let calendar = Calendar.current
        let hours = Int(selectedDuration.components(separatedBy: " ")[0]) ?? 0
        
        if let endDate = calendar.date(byAdding: .hour, value: hours, to: selectedTime) {
            let endTime = timeFormatter.string(from: endDate)
            return "\(hours) hours, from \(startTime) to \(endTime)"
        }
        
        return selectedDuration
    }
    
    var workloadDetails: String {
        return "\(childCount) \(childCount == 1 ? "child" : "children")"
    }
    
    // Raw price without formatting for calculations
    var rawPriceValue: Double {
        guard !selectedDuration.isEmpty else { return 0 }
        
        let basePriceString = PricingConfig.options[selectedDuration] ?? "0 đ"
        let cleanPrice = basePriceString.replacingOccurrences(of: ",", with: "").replacingOccurrences(of: " đ", with: "")
        
        guard let price = Double(cleanPrice) else { return 0 }
        
        // Apply multiplier based on child count
        let priceMultiplier = childCount >= 2 ? 1.3 : 1.0
        let finalPrice = price * priceMultiplier * (childCount > 2 ? Double(childCount) / 2.0 : 1.0)
        
        return finalPrice
    }
    
    // Formatted total price for display
    var totalPrice: String {
        return String(format: "%.0f VND", rawPriceValue)
    }
}

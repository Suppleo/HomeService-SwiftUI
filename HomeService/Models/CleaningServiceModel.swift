import SwiftUI
import Combine

class CleaningServiceModel: ObservableObject {
    // MonthlyCleaningView selections
    @Published var selectedDuration = "3 hours"
    @Published var isPremiumSelected = false
    @Published var prioritizeFavoriteTasks = true
    @Published var hasHousePets = false
    @Published var manuallyChooseTasker = false
    @Published var selectedAddress: Address?
    
    @Published var selectedCookingAddOn = false
    @Published var selectedIroningAddOn = false
    
    // WorkingTimeView selections
    @Published var selectedDate = Date()
    @Published var selectedTime = Date()
    @Published var isWeeklyScheduleEnabled = false
    @Published var noteText = ""
    
    // Computed properties for display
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
        let hours = Int(selectedDuration.components(separatedBy: " ")[0]) ?? 3
        
        if let endDate = calendar.date(byAdding: .hour, value: hours, to: selectedTime) {
            let endTime = timeFormatter.string(from: endDate)
            return "\(hours) hours, from \(startTime) to \(endTime)"
        }
        
        return "\(hours) hours"
    }
    
    var workloadDetails: String {
        switch selectedDuration {
        case "2 hours":
            return "Workload 55m² / 2 rooms"
        case "3 hours":
            return "Workload 85m² / 3 rooms"
        case "4 hours":
            return "Workload 105m² / 4 rooms"
        default:
            return "Workload 85m² / 3 rooms"
        }
    }
    
    var totalPrice: String {
        let basePrice: Int
        switch selectedDuration {
        case "2 hours":
            basePrice = 180000
        case "3 hours":
            basePrice = 270000
        case "4 hours":
            basePrice = 360000
        default:
            basePrice = 270000
        }
        
        return "\(basePrice) VND"
    }
}

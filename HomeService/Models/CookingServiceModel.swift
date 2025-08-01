import SwiftUI
import Combine

class CookingServiceModel: ObservableObject {
    // CookingServiceView selections
    @Published var numberOfPeople: Int = 3
    @Published var selectedCourses: String = "2 courses"
    @Published var preferStyle: String = "Northern"
    @Published var includeFruit: Bool = false
    @Published var selectedAddress: Address?
    
    // Course inputs for each option
    @Published var twoCourseInputs: [String] = ["", ""]
    @Published var threeCourseInputs: [String] = ["", "", ""]
    @Published var fourCourseInputs: [String] = ["", "", "", ""]
    
    // WorkingTimeView selections
    @Published var selectedDate = Date()
    @Published var selectedTime = Date()
    @Published var isWeeklyScheduleEnabled = false
    @Published var noteText = ""
    
    // Helper to get the active course inputs based on selection
    var activeCourseInputs: [String] {
        switch selectedCourses {
        case "2 courses":
            return twoCourseInputs
        case "3 courses":
            return threeCourseInputs
        case "4 courses":
            return fourCourseInputs
        default:
            return []
        }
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
        return timeFormatter.string(from: selectedTime)
    }
    
    // Display course details in Task Info
    var workloadDetails: String {
        var details = "\(numberOfPeople) \(numberOfPeople == 1 ? "person" : "people"), \(selectedCourses) (\(preferStyle) style)"
        
        // Add the course names if provided
        let courses = activeCourseInputs.filter { !$0.isEmpty }
        if !courses.isEmpty {
            details += "\nCourses: " + courses.joined(separator: ", ")
        }
        
        // Add fruit information if selected
        if includeFruit {
            details += "\nIncludes fruit for dessert"
        }
        
        return details
    }
    
    var cookingDuration: Int {
        switch selectedCourses {
        case "2 courses":
            return 2
        case "3 courses":
            return 3
        case "4 courses":
            return 4
        default:
            return 2
        }
    }
    
    // Calculate price based on number of people and courses
    var totalPrice: String {
        let basePrice: Int
        
        // Base price depends on number of courses
        switch selectedCourses {
        case "2 courses":
            basePrice = 120000
        case "3 courses":
            basePrice = 150000
        case "4 courses":
            basePrice = 180000
        default:
            basePrice = 120000
        }
        
        // Adjust price based on number of people (30,000 VND per additional person beyond 2)
        let additionalPeopleCost = max(0, numberOfPeople - 2) * 30000
        
        // Additional cost for fruit dessert
        let fruitCost = includeFruit ? 20000 : 0
        
        let totalPrice = basePrice + additionalPeopleCost + fruitCost
        
        return "\(totalPrice) VND"
    }
}

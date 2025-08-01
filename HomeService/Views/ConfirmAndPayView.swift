import SwiftUI
import Foundation
import MomoiOSSwiftSdk

// Tạo một class để xử lý thông báo MoMo
class MomoPaymentHandler: NSObject {
    var onAppOpenedFromMomo: (() -> Void)?
    
    @objc func momoNotificationReceived(notification: Notification) {
        print("LOG: MoMo đã mở lại ứng dụng")
        onAppOpenedFromMomo?()
    }
}

// Extension to handle MoMo payment
extension ConfirmAndPayView {
    // Setup MoMo payment
    func setupMomoPayment() {
        print("LOG: Thiết lập thanh toán MoMo")
        // Remove any existing observers to avoid duplicates
        NotificationCenter.default.removeObserver(momoHandler, name: NSNotification.Name(rawValue: "NoficationCenterTokenReceived"), object: nil)
        
        // Add observer for MoMo callback (khi MoMo mở lại app)
        NotificationCenter.default.addObserver(
            momoHandler,
            selector: #selector(MomoPaymentHandler.momoNotificationReceived),
            name: NSNotification.Name(rawValue: "NoficationCenterTokenReceived"),
            object: nil
        )
        
        // Set up callback khi MoMo mở lại ứng dụng
        momoHandler.onAppOpenedFromMomo = {
            print("LOG: MoMo UAT đã mở lại ứng dụng, tiến hành gọi API booking ngay lập tức")
            self.isLoading = true
            self.isWaitingForMomoCallback = false
            self.submitMomoBooking(orderInfo: nil) // Gọi API booking mà không cần orderInfo từ MoMo
        }
    }
    
    private func getUnitPrice() -> Int {
        if isCleaningModel {
            return 90000
        } else if isChildCareModel {
            return (viewModel as? ChildCareModel)?.childCount == 2 ? 200000 : 150000
        } else if isCookingModel {
            return 80000
        }
        return 1 // Default to avoid division by zero
    }
    
    // Initialize MoMo payment
    func initiateMomoPayment() {
        print("LOG: Bắt đầu khởi tạo thanh toán MoMo")
        // Tạo ID đặt hàng duy nhất
        let orderIdString = UUID().uuidString
        print("LOG: Tạo MoMo payment với orderId: \(orderIdString)")
        
        let paymentInfo = NSMutableDictionary()
        paymentInfo["merchantcode"] = "MOMOIQA420180417" // Đảm bảo đây là mã merchant hợp lệ
        paymentInfo["merchantname"] = "Monkey5 Services"
        paymentInfo["merchantnamelabel"] = "Service Provider"
        paymentInfo["orderId"] = orderIdString
        paymentInfo["amount"] = totalPriceValue
        paymentInfo["fee"] = 0
        
        // Create appropriate description based on service type
        let serviceDescription: String
        if isCleaningModel {
            serviceDescription = "Cleaning Service"
        } else if isChildCareModel {
            serviceDescription = "Child Care Service"
        } else if isCookingModel {
            serviceDescription = "Cooking Service"
        } else {
            serviceDescription = "Monkey5 Service"
        }
        
        let description = "\(serviceDescription) - \(formattedWorkingTime)"
        print("LOG: MoMo payment description: \(description)")
        
        paymentInfo["description"] = description
        paymentInfo["extra"] = "{\"userId\":\"\(SessionManager.shared.userId ?? "")\"}"
        paymentInfo["username"] = SessionManager.shared.fullName ?? "User"
        paymentInfo["appScheme"] = "momopartner" // Phải khớp với URL Scheme trong Info.plist
        
        // Lưu orderId để sử dụng sau nếu cần
        UserDefaults.standard.set(orderIdString, forKey: "lastMomoOrderId")
        UserDefaults.standard.synchronize()
        print("LOG: Đã lưu orderId vào UserDefaults: \(orderIdString)")
        
        // In toàn bộ thông tin thanh toán
        print("LOG: MoMo payment info: \(paymentInfo)")
        
        // Initialize MoMo payment information
        MoMoPayment.createPaymentInformation(info: paymentInfo)
        print("LOG: Đã tạo thông tin thanh toán MoMo")
        
        // Request token to open MoMo app
        print("LOG: Gửi yêu cầu mở app MoMo")
        MoMoPayment.requestToken()
    }
    
    // Submit booking with MoMo payment confirmation
    func submitMomoBooking(orderInfo: NSMutableDictionary?) {
        print("LOG: Đang gửi booking với thanh toán MoMo (không cần dữ liệu từ MoMo)")
        
        guard let userId = SessionManager.shared.userId else {
            errorMessage = "User ID không có sẵn. Vui lòng đăng nhập lại."
            isLoading = false
            print("LOG LỖI: User ID không có sẵn")
            return
        }
        
        let bookingRequest = BookingRequest(
            customerId: userId,
            serviceId: serviceId,
            staffId: "50000000-0000-0000-0000-000000000001",
            serviceStartTime: serviceStartTime,
            serviceEndTime: serviceStartTime,
            serviceUnitAmount: totalPriceValue / getUnitPrice()
        )
        
        guard let url = URL(string: "https://monkey5-backend.onrender.com/api/Bookings") else {
            isLoading = false
            errorMessage = "URL không hợp lệ"
            print("LOG LỖI: URL không hợp lệ")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60
        
        // Thêm thông tin thanh toán MoMo vào request
        var bookingDict = try? JSONEncoder().encode(bookingRequest)
        if var bookingData = try? JSONSerialization.jsonObject(with: bookingDict!) as? [String: Any] {
            bookingData["paymentMethod"] = "MoMo"
            // Không cần thêm thông tin từ MoMo nữa vì không đợi dữ liệu
            bookingData["momoPhoneNumber"] = nil
            bookingData["momoTransactionData"] = nil
            
            // Thêm locationId nếu có
            if let selectedAddress = self.selectedAddress, let locationId = selectedAddress.locationId {
                bookingData["locationId"] = locationId
            } else {
                bookingData["locationId"] = "10000000-0000-0000-0000-000000000001"
            }
            
            // Thêm note nếu có
            if !self.noteText.isEmpty {
                bookingData["note"] = self.noteText
            }
            
            // Tính thời gian kết thúc
            if let startTime = bookingData["serviceStartTime"] as? String {
                let endTime = calculateEndTime(startTime: startTime, unitAmount: bookingData["serviceUnitAmount"] as? Int ?? 1)
                bookingData["serviceEndTime"] = endTime
            }
            
            bookingDict = try? JSONSerialization.data(withJSONObject: bookingData)
            request.httpBody = bookingDict
            
            print("LOG: Gửi yêu cầu thanh toán MoMo đến \(url.absoluteString)")
            if let requestBody = String(data: bookingDict!, encoding: .utf8) {
                print("LOG: Body của request MoMo: \(requestBody)")
            }
        }
        
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.timeoutIntervalForRequest = 60.0
        sessionConfig.timeoutIntervalForResource = 120.0
        let session = URLSession(configuration: sessionConfig)
        
        let task = session.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                if let error = error {
                    print("LOG LỖI: Chi tiết lỗi thanh toán MoMo: \(error)")
                    self.errorMessage = "Lỗi: \(error.localizedDescription)"
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    print("LOG LỖI: Phản hồi không hợp lệ từ server")
                    self.errorMessage = "Phản hồi không hợp lệ"
                    return
                }
                
                print("LOG: Mã trạng thái phản hồi thanh toán MoMo: \(httpResponse.statusCode)")
                
                if let responseData = data, let responseStr = String(data: responseData, encoding: .utf8) {
                    print("LOG: Dữ liệu phản hồi thanh toán MoMo: \(responseStr)")
                }
                
                if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                    print("LOG: Đặt lịch thành công, hiển thị TaskPostedView")
                    self.isTaskPosted = true
                } else {
                    if let data = data, let errorResponse = String(data: data, encoding: .utf8) {
                        print("LOG LỖI: Phản hồi lỗi máy chủ: \(errorResponse)")
                        self.errorMessage = "Lỗi máy chủ: \(errorResponse)"
                    } else {
                        print("LOG LỖI: Mã trạng thái lỗi: \(httpResponse.statusCode)")
                        self.errorMessage = "Lỗi máy chủ: Mã trạng thái \(httpResponse.statusCode)"
                    }
                }
            }
        }
        
        task.resume()
        print("LOG: Bắt đầu gửi yêu cầu API đặt lịch với MoMo")
    }
    
    private func calculateEndTime(startTime: String, unitAmount: Int) -> String {
        let dateFormatter = ISO8601DateFormatter()
        guard let date = dateFormatter.date(from: startTime) else {
            return startTime
        }
        let calendar = Calendar.current
        if let endDate = calendar.date(byAdding: .hour, value: unitAmount, to: date) {
            return dateFormatter.string(from: endDate)
        }
        return startTime
    }
}

struct BookingRequest: Codable {
    let customerId: String
    let serviceId: String
    let staffId: String
    let serviceStartTime: String
    let serviceEndTime: String
    let serviceUnitAmount: Int
}


struct ConfirmAndPayView<T: ObservableObject>: View {
    @Environment(\.presentationMode) var presentationMode
        @ObservedObject var viewModel: T
        @State private var isTaskPosted = false
        @State private var selectedPaymentMethod: PaymentMethod? = .cash
        @State private var showPaymentMethodSelection = false
        @State private var isLoading = false
        @State private var errorMessage: String? = nil
        @State private var isWaitingForMomoCallback = false
        
        // Thêm đối tượng xử lý MoMo
        private let momoHandler = MomoPaymentHandler()
        
    private var selectedAddress: Address? {
        if let cleaningModel = viewModel as? CleaningServiceModel {
            return cleaningModel.selectedAddress
        } else if let childCareModel = viewModel as? ChildCareModel {
            return childCareModel.selectedAddress
        } else if let cookingModel = viewModel as? CookingServiceModel {
            return cookingModel.selectedAddress
        }
        return nil
    }
    
    // Service IDs mapping
    private let serviceIds = [
            "Cleaning": "20000000-0000-0000-0000-000000000001",
            "Child care (1 child)": "20000000-0000-0000-0000-000000000002",
            "Child care (2 children)": "20000000-0000-0000-0000-000000000003",
            "Cooking": "20000000-0000-0000-0000-000000000004"
        ]
    
    // Helper properties to access model data
    private var isChildCareModel: Bool {
        return viewModel is ChildCareModel
    }
    
    private var isCleaningModel: Bool {
        return viewModel is CleaningServiceModel
    }
    
    private var isCookingModel: Bool {
        return viewModel is CookingServiceModel
    }
    
    private var serviceId: String {
        if isCleaningModel {
            return serviceIds["Cleaning"] ?? ""
        } else if isChildCareModel {
            // Check for number of children if available in the model
            if let childCareModel = viewModel as? ChildCareModel, childCareModel.childCount == 2 {
                return serviceIds["Child care (2 children)"] ?? ""
            } else {
                return serviceIds["Child care (1 child)"] ?? ""
            }
        } else if isCookingModel {
            return serviceIds["Cooking"] ?? ""
        }
        return ""
    }
    
    private var formattedWorkingTime: String {
        if let cleaningModel = viewModel as? CleaningServiceModel {
            return cleaningModel.formattedWorkingTime
        } else if let childCareModel = viewModel as? ChildCareModel {
            return childCareModel.formattedWorkingTime
        } else if let cookingModel = viewModel as? CookingServiceModel {
            return cookingModel.formattedWorkingTime
        }
        return ""
    }
    
    private var formattedDuration: String {
        if let cleaningModel = viewModel as? CleaningServiceModel {
            return cleaningModel.formattedDuration
        } else if let childCareModel = viewModel as? ChildCareModel {
            return childCareModel.formattedDuration
        } else if let cookingModel = viewModel as? CookingServiceModel {
            return cookingModel.formattedDuration
        }
        return ""
    }
    
    private var taskDetails: String {
        if let cleaningModel = viewModel as? CleaningServiceModel {
            return cleaningModel.workloadDetails
        } else if let childCareModel = viewModel as? ChildCareModel {
            return childCareModel.workloadDetails
        } else if let cookingModel = viewModel as? CookingServiceModel {
            return cookingModel.workloadDetails
        }
        return ""
    }
    
    private var totalPrice: String {
        if let cleaningModel = viewModel as? CleaningServiceModel {
            return cleaningModel.totalPrice
        } else if let childCareModel = viewModel as? ChildCareModel {
            return childCareModel.totalPrice
        } else if let cookingModel = viewModel as? CookingServiceModel {
            return cookingModel.totalPrice
        }
        return ""
    }
    
    private var totalPriceValue: Int {
        let priceString = totalPrice.replacingOccurrences(of: " VND", with: "")
        return Int(priceString) ?? 0
    }
    
    private var hasHousePets: Bool {
        (viewModel as? CleaningServiceModel)?.hasHousePets ?? false
    }
    
    private var manuallyChooseTasker: Bool {
        (viewModel as? CleaningServiceModel)?.manuallyChooseTasker ?? false
    }
    
    private var prioritizeFavoriteTasks: Bool {
        (viewModel as? CleaningServiceModel)?.prioritizeFavoriteTasks ?? false
    }
    
    private var noteText: String {
        if let cleaningModel = viewModel as? CleaningServiceModel {
            return cleaningModel.noteText
        } else if let childCareModel = viewModel as? ChildCareModel {
            return childCareModel.noteText
        } else if let cookingModel = viewModel as? CookingServiceModel {
            return cookingModel.noteText
        }
        return ""
    }
    
    // Date manipulation for API
    private var serviceStartTime: String {
        let dateFormatter = ISO8601DateFormatter()
        
        if let cleaningModel = viewModel as? CleaningServiceModel {
            return dateFormatter.string(from: combineDateTime(date: cleaningModel.selectedDate, time: cleaningModel.selectedTime))
        } else if let childCareModel = viewModel as? ChildCareModel {
            return dateFormatter.string(from: combineDateTime(date: childCareModel.selectedDate, time: childCareModel.selectedTime))
        } else if let cookingModel = viewModel as? CookingServiceModel {
            return dateFormatter.string(from: combineDateTime(date: cookingModel.selectedDate, time: cookingModel.selectedTime))
        }
        return dateFormatter.string(from: Date())
    }
    
    // Cooking specific properties
    private var numberOfPeople: Int {
        (viewModel as? CookingServiceModel)?.numberOfPeople ?? 0
    }
    
    private var preferStyle: String {
        (viewModel as? CookingServiceModel)?.preferStyle ?? ""
    }
    
    private var includeFruit: Bool {
        (viewModel as? CookingServiceModel)?.includeFruit ?? false
    }
    
    var body: some View {
            VStack(spacing: 0) {
                // Back button
                HStack {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                    }
                    Spacer()
                }
                .padding()
                
                Text("Confirm and Pay")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Location section
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Location")
                                .font(.headline)
                            
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Image(systemName: "mappin")
                                        .foregroundColor(.orange)
                                    // Hiển thị tên đường từ địa chỉ được chọn
                                    Text(selectedAddress?.street ?? "No address selected")
                                }
                                
                                // Hiển thị thông tin chi tiết của địa chỉ
                                if let address = selectedAddress {
                                    Text("\(address.city), \(address.state) \(address.zipCode), \(address.country)")
                                        .foregroundColor(.gray)
                                        .font(.caption)
                                } else {
                                    Text("Address details not available")
                                        .foregroundColor(.gray)
                                        .font(.caption)
                                }
                                
                                HStack {
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.orange)
                                    Text(SessionManager.shared.fullName ?? "User")
                                    
                                    Spacer()
                                    
                                    Text(SessionManager.shared.phoneNumeber ?? "")
                                }
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                        }
                        
                        // Task Info section - Display selections from previous screens
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Task Info")
                                .font(.headline)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Working time")
                                    Spacer()
                                    Text(formattedWorkingTime)
                                }
                                
                                Divider()
                                
                                HStack {
                                    Text("Duration")
                                    Spacer()
                                    Text(formattedDuration)
                                }
                                
                                Divider()
                                
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Text("Task details")
                                        Spacer()
                                    }
                                    Text(taskDetails)
                                        .foregroundColor(.gray)
                                }
                                
                                // Display options if selected (only for CleaningServiceModel)
                                if isCleaningModel && (hasHousePets || manuallyChooseTasker || prioritizeFavoriteTasks) {
                                    Divider()
                                    
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Selected options:")
                                            .fontWeight(.medium)
                                        
                                        if hasHousePets {
                                            HStack {
                                                Image(systemName: "pawprint.fill")
                                                    .foregroundColor(.orange)
                                                Text("House with pets")
                                            }
                                        }
                                        
                                        if manuallyChooseTasker {
                                            HStack {
                                                Image(systemName: "person.fill")
                                                    .foregroundColor(.orange)
                                                Text("Manually choose Tasker")
                                            }
                                        }
                                        
                                        if prioritizeFavoriteTasks {
                                            HStack {
                                                Image(systemName: "heart.fill")
                                                    .foregroundColor(.orange)
                                                Text("Prioritize favorite Taskers")
                                            }
                                        }
                                    }
                                }
                                
                                // Cooking-specific options
                                if isCookingModel {
                                    Divider()
                                    
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Cooking preferences:")
                                            .fontWeight(.medium)
                                        
                                        HStack {
                                            Image(systemName: "person.2")
                                                .foregroundColor(.orange)
                                            Text("Number of people: \(numberOfPeople)")
                                        }
                                        
                                        HStack {
                                            Image(systemName: "map")
                                                .foregroundColor(.orange)
                                            Text("Style: \(preferStyle)")
                                        }
                                        
                                        if includeFruit {
                                            HStack {
                                                Image(systemName: "leaf")
                                                    .foregroundColor(.orange)
                                                Text("Includes fruit dessert")
                                            }
                                        }
                                    }
                                }
                                
                                // Display note if provided
                                if !noteText.isEmpty {
                                    Divider()
                                    
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("Note for Tasker:")
                                            .fontWeight(.medium)
                                        Text(noteText)
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(10)
                        }
                        
                        // Payment method section
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Payment method")
                                .font(.headline)
                            
                            Button(action: {
                                showPaymentMethodSelection = true
                            }) {
                                HStack {
                                    HStack {
                                        Image(systemName: selectedPaymentMethod?.icon ?? "dollarsign.circle")
                                            .foregroundColor(.orange)
                                        Text(selectedPaymentMethod?.rawValue ?? "Cash")
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(10)
                            }
                        }
                        
                        // Total amount
                        HStack {
                            Text("Total")
                                .font(.headline)
                            
                            Spacer()
                            
                            Text(totalPrice)
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        .padding()
                        
                        // Error message if any
                        if let errorMessage = errorMessage {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .padding()
                        }
                    }
                    .padding()
                }
                
                // Book button
                Button(action: {
                    if selectedPaymentMethod == .momo {
                        isLoading = true
                        isWaitingForMomoCallback = true // Đánh dấu đang chờ callback
                        initiateMomoPayment()
                    } else {
                        submitBooking()
                    }	
                }) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .padding()
                    } else {
                        Text("Book")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)	
                            .cornerRadius(10)
                            .padding()
                    }
                }
                .disabled(isLoading || isWaitingForMomoCallback)
                .fullScreenCover(isPresented: $isTaskPosted) {
                    TaskPostedView()
                }
            }
            .sheet(isPresented: $showPaymentMethodSelection) {
                PaymentMethodView(selectedPaymentMethod: $selectedPaymentMethod)
            }
            .onAppear {
                setupMomoPayment()
            }
            .onDisappear {
                // Remove observers when view disappears
                NotificationCenter.default.removeObserver(momoHandler, name: NSNotification.Name(rawValue: "NoficationCenterTokenReceived"), object: nil)
            }
        }
    
    private func combineDateTime(date: Date, time: Date) -> Date {
        let calendar = Calendar.current
        
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
        
        var combinedComponents = DateComponents()
        combinedComponents.year = dateComponents.year
        combinedComponents.month = dateComponents.month
        combinedComponents.day = dateComponents.day
        combinedComponents.hour = timeComponents.hour
        combinedComponents.minute = timeComponents.minute
        
        return calendar.date(from: combinedComponents) ?? Date()
    }
    
    private func submitBooking() {
        guard let userId = SessionManager.shared.userId else {
            errorMessage = "User ID not available. Please log in again."
            print("LOG LỖI: User ID không có sẵn khi thanh toán tiền mặt")
            return
        }
        
        isLoading = true
        errorMessage = nil
        print("LOG: Bắt đầu gửi yêu cầu đặt lịch với thanh toán tiền mặt")
        
        let bookingRequest = BookingRequest(
            customerId: userId,
            serviceId: serviceId,
            staffId: "50000000-0000-0000-0000-000000000001",
            serviceStartTime: serviceStartTime,
            serviceEndTime: serviceStartTime,
            serviceUnitAmount: totalPriceValue / getUnitPrice()
        )
        
        guard let url = URL(string: "https://monkey5-backend.onrender.com/api/Bookings") else {
            isLoading = false
            errorMessage = "Invalid URL"
            print("LOG LỖI: URL không hợp lệ khi thanh toán tiền mặt")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            // Chuyển đổi request sang dictionary để thêm thông tin
            var bookingData = try JSONSerialization.jsonObject(with: JSONEncoder().encode(bookingRequest)) as? [String: Any] ?? [:]
            
            // Thêm phương thức thanh toán
            bookingData["paymentMethod"] = "Cash"
            
            // Thêm locationId nếu có
            if let selectedAddress = self.selectedAddress, let locationId = selectedAddress.locationId {
                bookingData["locationId"] = locationId
            } else {
                bookingData["locationId"] = "10000000-0000-0000-0000-000000000001"
            }
            
            // Thêm note nếu có
            if !self.noteText.isEmpty {
                bookingData["note"] = self.noteText
            }
            
            // Tính thời gian kết thúc
            if let startTime = bookingData["serviceStartTime"] as? String {
                let endTime = calculateEndTime(startTime: startTime, unitAmount: bookingData["serviceUnitAmount"] as? Int ?? 1)
                bookingData["serviceEndTime"] = endTime
            }
            
            // Chuyển dictionary thành data
            let jsonData = try JSONSerialization.data(withJSONObject: bookingData)
            request.httpBody = jsonData
            
            // In body request để debug
            if let requestBody = String(data: jsonData, encoding: .utf8) {
                print("LOG: Body của request thanh toán tiền mặt: \(requestBody)")
            }
            
            URLSession.shared.dataTask(with: request) { data, response, error in
                DispatchQueue.main.async {
                    isLoading = false
                    
                    if let error = error {
                        print("LOG LỖI: Lỗi khi thanh toán tiền mặt: \(error.localizedDescription)")
                        errorMessage = "Error: \(error.localizedDescription)"
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse else {
                        print("LOG LỖI: Phản hồi không hợp lệ khi thanh toán tiền mặt")
                        errorMessage = "Invalid response"
                        return
                    }
                    
                    print("LOG: Mã trạng thái phản hồi thanh toán tiền mặt: \(httpResponse.statusCode)")
                    
                    if let responseData = data, let responseStr = String(data: responseData, encoding: .utf8) {
                        print("LOG: Dữ liệu phản hồi thanh toán tiền mặt: \(responseStr)")
                    }
                    
                    if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                        print("LOG: Đặt lịch thành công với thanh toán tiền mặt, hiển thị TaskPostedView")
                        isTaskPosted = true
                    } else {
                        if let data = data, let errorResponse = String(data: data, encoding: .utf8) {
                            print("LOG LỖI: Phản hồi lỗi máy chủ khi thanh toán tiền mặt: \(errorResponse)")
                            errorMessage = "Server error: \(errorResponse)"
                        } else {
                            print("LOG LỖI: Mã trạng thái lỗi khi thanh toán tiền mặt: \(httpResponse.statusCode)")
                            errorMessage = "Server error: Status code \(httpResponse.statusCode)"
                        }
                    }
                }
            }.resume()
            print("LOG: Đã gửi yêu cầu API đặt lịch với thanh toán tiền mặt")
        } catch {
            isLoading = false
            print("LOG LỖI: Lỗi mã hóa request khi thanh toán tiền mặt: \(error.localizedDescription)")
            errorMessage = "Error encoding request: \(error.localizedDescription)"
        }
    }
}

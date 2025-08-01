import SwiftUI
import Combine
import Network


struct CancelBookingRequest: Codable {
    let bookingId: String
    let status: String
    let note: String
}
// MARK: - API Models
struct BookingCustomerInfo: Codable, Hashable {
    let userId: String
    let fullName: String
    let email: String
    let phoneNumber: String
    let dateOfBirth: String
    let gender: String
    let idNumber: String
    let role: String
    let locationId: String?
    let location: BookingLocationInfo?
    let registrationDate: String
}

struct BookingLocationInfo: Codable, Hashable {
    // Add location properties as needed
}

struct BookingStaffInfo: Codable, Hashable {
    let userId: String
    let fullName: String
    let email: String
    let phoneNumber: String
    let dateOfBirth: String
    let gender: String
    let idNumber: String
    let role: String
    let avgRating: Double
    let status: String
}

struct BookingServiceInfo: Codable, Hashable {
    let serviceId: String
    let serviceName: String
    let description: String
    let unitPrice: Double
    let unitType: String
}

struct BookingRecord: Codable, Identifiable, Hashable {
    let bookingId: String
    let customerId: String
    let customer: BookingCustomerInfo
    let staffId: String
    let staff: BookingStaffInfo
    let serviceId: String
    let service: BookingServiceInfo
    let status: String
    let bookingDateTime: String
    let serviceStartTime: String
    let serviceEndTime: String
    let serviceUnitAmount: Int
    let totalPrice: Double
    let note: String?
    
    var id: String { bookingId }
    
    // Helper computed properties
    var formattedServiceDate: String {
        formatApiDateString(serviceStartTime)
    }
    
    var formattedBookingDate: String {
        formatApiDateString(bookingDateTime)
    }
    
    var durationString: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSZ"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let startDate = dateFormatter.date(from: serviceStartTime) else {
            return "\(serviceUnitAmount) hours"
        }
        
        // Tính thời gian kết thúc bằng cách thêm serviceUnitAmount giờ vào thời gian bắt đầu
        let endDate = Calendar.current.date(byAdding: .hour, value: serviceUnitAmount, to: startDate)
        
        // Định dạng thời gian
        dateFormatter.dateFormat = "hh:mm a"
        let formattedStartTime = dateFormatter.string(from: startDate)
        let formattedEndTime = endDate.map { dateFormatter.string(from: $0) } ?? ""
        
        return "\(serviceUnitAmount) hours, from \(formattedStartTime) to \(formattedEndTime)"
    }
    
    var formattedPrice: String {
        return String(format: "%.0f đ", totalPrice)
    }
    
    // Date formatting helpers
    private func formatApiDateString(_ dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSZ"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = dateFormatter.date(from: dateString) {
            dateFormatter.dateFormat = "EEEE, MM/dd/yyyy"
            return dateFormatter.string(from: date)
        }
        return dateString
    }
    
    private func formatApiTimeString(_ dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSZ"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = dateFormatter.date(from: dateString) {
            dateFormatter.dateFormat = "hh:mm a"
            return dateFormatter.string(from: date)
        }
        return ""
    }
}

// MARK: - Network Monitor
class NetworkMonitor {
    static let shared = NetworkMonitor()
    private let monitor = NWPathMonitor()
    private(set) var isConnected: Bool = true // Default to true to prevent false negatives during initialization
    private let connectionStatusSubject = PassthroughSubject<Bool, Never>()
    
    var connectionStatusPublisher: AnyPublisher<Bool, Never> {
        connectionStatusSubject.eraseToAnyPublisher()
    }
    
    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let connected = path.status == .satisfied
            self?.isConnected = connected
            self?.connectionStatusSubject.send(connected)
        }
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.start(queue: queue)
    }
}

// MARK: - API Service
class CustomerBookingApiService {
    static let shared = CustomerBookingApiService()
    private let session: URLSession
    
    private init() {
        // Configure URLSession with improved settings
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        configuration.waitsForConnectivity = true
        self.session = URLSession(configuration: configuration)
    }
    
    
    func fetchBookingsForCustomer(customerId: String) -> AnyPublisher<[BookingRecord], Error> {
        let urlString = "https://monkey5-backend.onrender.com/api/Bookings/customer/\(customerId)"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: url)
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                
                switch httpResponse.statusCode {
                case 200:
                    return data
                case 401, 403:
                    throw NSError(domain: "Lỗi xác thực", code: httpResponse.statusCode, userInfo: nil)
                case 404:
                    // Empty data is not an error, return empty array
                    return "[]".data(using: .utf8)!
                case 500...599:
                    throw NSError(domain: "Lỗi máy chủ", code: httpResponse.statusCode, userInfo: nil)
                default:
                    throw NSError(domain: "Lỗi không xác định", code: httpResponse.statusCode, userInfo: nil)
                }
            }
            .decode(type: [BookingRecord].self, decoder: JSONDecoder())
            .catch { error -> AnyPublisher<[BookingRecord], Error> in
                // Log error for debugging
                print("Error fetching bookings: \(error.localizedDescription)")
                
                // For network-related errors, return specific error
                if let urlError = error as? URLError {
                    switch urlError.code {
                    case .notConnectedToInternet, .networkConnectionLost:
                        return Fail(error: NSError(domain: "Không có kết nối internet", code: -1, userInfo: nil)).eraseToAnyPublisher()
                    case .timedOut:
                        return Fail(error: NSError(domain: "Kết nối máy chủ quá thời gian", code: -1, userInfo: nil)).eraseToAnyPublisher()
                    default:
                        break
                    }
                }
                
                // Propagate the original error
                return Fail(error: error).eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}


// MARK: - View Models
class CustomerBookingsViewModel: ObservableObject {
    @Published var customerBookings: [BookingRecord] = []
    @Published var isLoadingBookings = false
    @Published var bookingFetchError: String?
    @Published var retryAttempt = 0
    private var cancellables = Set<AnyCancellable>()
    private let maxRetryAttempts = 2
    private var hasCompletedInitialLoad = false
    
    init() {
        // Subscribe to network status changes
        NetworkMonitor.shared.connectionStatusPublisher
            .filter { $0 } // Only care about when connection is restored
            .dropFirst() // Skip initial value
            .sink { [weak self] _ in
                // Auto-retry when network becomes available again
                if self?.isLoadingBookings == false && self?.bookingFetchError != nil {
                    self?.loadCustomerBookings()
                }
            }
            .store(in: &cancellables)
    }
    
    
    
    func loadCustomerBookings() {
        // Stop if already loading
        guard !isLoadingBookings else { return }
        
        // Check network connectivity first
        guard NetworkMonitor.shared.isConnected else {
            self.bookingFetchError = "Không có kết nối internet"
            return
        }
        
        // Validate user ID
        guard let userId = SessionManager.shared.userId, !userId.isEmpty else {
            self.bookingFetchError = "Không tìm thấy ID người dùng"
            return
        }
        
        // Reset retry count on manual refresh
        retryAttempt = 0
        performFetch(userId: userId)
    }
    
    private func performFetch(userId: String) {
        isLoadingBookings = true
        bookingFetchError = nil
        
        let timeout = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            if self.isLoadingBookings {
                // Only timeout if actually still loading
                self.handleFetchError(NSError(domain: "Kết nối máy chủ quá thời gian", code: -1, userInfo: nil))
            }
        }
        
        // Set timeout for 15 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 15, execute: timeout)
        
        CustomerBookingApiService.shared.fetchBookingsForCustomer(customerId: userId)
            .sink(receiveCompletion: { [weak self] completion in
                // Cancel timeout
                timeout.cancel()
                
                if case .failure(let error) = completion {
                    self?.handleFetchError(error)
                } else {
                    self?.isLoadingBookings = false
                    self?.hasCompletedInitialLoad = true
                }
            }, receiveValue: { [weak self] bookings in
                // Success - update values with fetched bookings
                self?.customerBookings = bookings
                self?.isLoadingBookings = false
                self?.bookingFetchError = nil
                self?.hasCompletedInitialLoad = true
                print("Đã tải thành công \(bookings.count) đơn đặt hàng")
            })
            .store(in: &cancellables)
    }
    
    private func handleFetchError(_ error: Error) {
        print("Lỗi khi tải dữ liệu: \(error.localizedDescription)")
        
        // Check if we can retry
        if retryAttempt < maxRetryAttempts {
            retryAttempt += 1
            print("Đang thử lại lần \(retryAttempt)...")
            
            // Wait a bit longer each retry
            let delay = Double(retryAttempt) * 1.5
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self = self, let userId = SessionManager.shared.userId else { return }
                self.performFetch(userId: userId)
            }
        } else {
            // Max retries hit - show error
            isLoadingBookings = false
            bookingFetchError = error.localizedDescription
        }
    }
}

// MARK: - Helper View for Consistent Detail Rows
struct BookingDetailRow: View {
    let icon: String
    let title: String
    let value: String
    var valueColor: Color = .gray
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.orange)
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(valueColor)
        }
    }
}

// MARK: - Service History Detail View
struct ServiceHistoryDetailView: View {
    let booking: BookingRecord
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header with Service Name
                HStack {
                    Text(booking.service.serviceName)
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    Text(booking.status)
                        .foregroundColor(getBookingStatusColor(status: booking.status))
                }
                .padding(.bottom, 10)
                
                // Address Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Address")
                        .font(.headline)
                    
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.orange)
                        VStack(alignment: .leading) {
                            Text(SessionManager.shared.location ?? "Address not available")
                            Text(SessionManager.shared.location ?? "Address details not available")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    if let locationId = SessionManager.shared.locationId {
                        HStack {
                            Image(systemName: "building.2.fill")
                                .foregroundColor(.orange)
                            Text("Address Details")
                            Text(locationId)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(.orange)
                        Text(booking.customer.fullName)
                        Text(booking.customer.phoneNumber)
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
                
                // Task Details Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Task details")
                        .font(.headline)
                    
                    BookingDetailRow(icon: "calendar", title: "Working time", value: "\(booking.formattedServiceDate) - \(formatApiDateTime(booking.serviceStartTime))")
                    BookingDetailRow(icon: "clock", title: "Duration", value: booking.durationString)
                    
                    if booking.status == "Cancelled" {
                        HStack {
                            Image(systemName: "note.text")
                                .foregroundColor(.orange)
                            VStack(alignment: .leading) {
                                Text("Note")
                                Text("Cancelled at \(formatCancellationDateTime(booking.bookingDateTime))")
                                    .foregroundColor(.gray)
                                Text("Reason for cancellation")
                                Text(booking.note ?? "No reason provided")
                                    .foregroundColor(.orange)
                            }
                        }
                    } else if let note = booking.note, !note.isEmpty {
                        HStack {
                            Image(systemName: "note.text")
                                .foregroundColor(.orange)
                            VStack(alignment: .leading) {
                                Text("Note")
                                Text(note)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
                
                // Payment Details Section
                VStack(alignment: .leading, spacing: 10) {
                    Text("Payment details")
                        .font(.headline)
                    
                    BookingDetailRow(icon: "dollarsign.circle", title: "Service cost", value: booking.formattedPrice)
                    BookingDetailRow(icon: "creditcard", title: "Payment method", value: "Cash")
                    BookingDetailRow(icon: "sum", title: "Total Payment", value: booking.formattedPrice, valueColor: .green)
                    
                    if booking.status == "Cancelled" {
                        BookingDetailRow(icon: "xmark.circle", title: "Cancellation fee", value: "0 đ", valueColor: .red)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle(booking.service.serviceName)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                }
            }
        }
    }
    
    // Helper functions for formatting
    private func getBookingStatusColor(status: String) -> Color {
        switch status {
        case "Cancelled":
            return .red
        case "Completed":
            return .green
        case "Pending":
            return .orange
        default:
            return .gray
        }
    }
    
    private func formatApiDateTime(_ dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSZ"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = dateFormatter.date(from: dateString) {
            dateFormatter.dateFormat = "hh:mm a"
            return dateFormatter.string(from: date)
        }
        return ""
    }
    
    private func formatCancellationDateTime(_ dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSZ"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = dateFormatter.date(from: dateString) {
            dateFormatter.dateFormat = "EEEE, HH:mm - MM/dd/yyyy"
            return dateFormatter.string(from: date)
        }
        return ""
    }
}

// MARK: - Booking Card View
struct BookingCardView: View {
    let booking: BookingRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                // Service Name and Status
                HStack {
                    Text(booking.service.serviceName)
                        .font(.headline)
                    Spacer()
                    Text(booking.status)
                        .font(.caption)
                        .foregroundColor(getBookingStatusColor(status: booking.status))
                }
                
                // Posted Date
                Text("Posted at \(formatShortApiDate(booking.bookingDateTime))")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                // Service Details
                VStack(alignment: .leading, spacing: 5) {
                    // Date
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.orange)
                        Text(booking.formattedServiceDate)
                            .font(.subheadline)
                    }
                    
                    // Duration
                    HStack {
                        Image(systemName: "clock")
                            .foregroundColor(.orange)
                        Text(booking.durationString)
                            .font(.subheadline)
                    }
                    
                    // Price
                    HStack {
                        Image(systemName: "dollarsign.circle")
                            .foregroundColor(.orange)
                        Text(booking.formattedPrice)
                            .font(.subheadline)
                    }
                    
                    // Location
                    HStack {
                        Image(systemName: "location")
                            .foregroundColor(.orange)
                        Text(SessionManager.shared.location ?? "Location not available")
                            .font(.caption)
                            .lineLimit(2)
                    }
                }
                
                // Staff Status
                if booking.status == "Pending" {
                    Text("Waiting for staff to accept")
                        .font(.caption)
                        .foregroundColor(.orange)
                } else if booking.status == "Confirmed" {
                    Text("Service confirmed with \(booking.staff.fullName)")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(10)
            .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // Helper functions
    private func getBookingStatusColor(status: String) -> Color {
        switch status {
        case "Cancelled":
            return .red
        case "Completed":
            return .green
        case "Pending":
            return .orange
        default:
            return .gray
        }
    }
    
    private func formatShortApiDate(_ dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSZ"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        if let date = dateFormatter.date(from: dateString) {
            dateFormatter.dateFormat = "MM/dd/yyyy"
            return dateFormatter.string(from: date)
        }
        return dateString
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    let message: String
    let imageName: String
    let buttonText: String
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: imageName)
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.7))
                .padding()
            
            Text(message)
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: action) {
                Text(buttonText)
                    .fontWeight(.medium)
                    .padding()
                    .frame(maxWidth: 200)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Spacer()
        }
    }
}

// MARK: - Main Activity View
struct ActivityView: View {
    @StateObject private var viewModel = CustomerBookingsViewModel()
    @State private var selectedBooking: BookingRecord?
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background color
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                // Main content
                Group {
                    if viewModel.isLoadingBookings {
                        LoadingView(
                            retryAttempt: viewModel.retryAttempt,
                            onCancel: {
                                viewModel.isLoadingBookings = false
                                viewModel.bookingFetchError = "Đã hủy tải dữ liệu"
                            }
                        )
                    } else if let errorMessage = viewModel.bookingFetchError {
                        EmptyStateView(
                            message: "Lỗi: \(errorMessage)",
                            imageName: "exclamationmark.triangle",
                            buttonText: "Thử Lại",
                            action: { viewModel.loadCustomerBookings() }
                        )
                    } else if viewModel.customerBookings.isEmpty {
                        EmptyStateView(
                            message: "Bạn chưa có đơn đặt hàng nào",
                            imageName: "calendar.badge.exclamationmark",
                            buttonText: "Làm Mới",
                            action: { viewModel.loadCustomerBookings() }
                        )
                    } else {
                        BookingListView(
                            bookings: viewModel.customerBookings,
                            onRefresh: { viewModel.loadCustomerBookings() },
                            onSelectBooking: { booking in
                                selectedBooking = booking
                            }
                        )
                    }
                }
            }
            .navigationTitle("History")
            .onAppear {
                if viewModel.customerBookings.isEmpty && !viewModel.isLoadingBookings {
                    viewModel.loadCustomerBookings()
                }
            }
        }
        .fullScreenCover(item: $selectedBooking) { booking in
            NavigationView {
                ServiceHistoryDetailView(booking: booking)
                    .navigationTitle("Detail")
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

// MARK: - Loading View
struct LoadingView: View {
    let retryAttempt: Int
    let onCancel: () -> Void
    @State private var showCancelButton = false
    
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            if retryAttempt > 0 {
                Text("Đang thử lại lần \(retryAttempt)...")
                    .font(.headline)
            } else {
                Text("Đang tải dữ liệu đặt hàng...")
                    .font(.headline)
            }
            
            Text("Vui lòng đợi, quá trình này có thể mất vài giây")
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if showCancelButton {
                Button("Hủy") {
                    onCancel()
                }
                .padding(.top)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12)
            .fill(Color(.systemBackground))
            .shadow(color: .black.opacity(0.1), radius: 10))
        .padding()
        .onAppear {
            // Show cancel button after 5 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                withAnimation {
                    showCancelButton = true
                }
            }
        }
    }
}

// MARK: - Booking List View
struct BookingListView: View {
    let bookings: [BookingRecord]
    let onRefresh: () -> Void
    let onSelectBooking: (BookingRecord) -> Void
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(bookings) { booking in
                    BookingCardView(booking: booking) {
                        onSelectBooking(booking)
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .refreshable {
            onRefresh()
        }
    }
}

struct ActivityView_Previews: PreviewProvider {
    static var previews: some View {
        ActivityView()
    }
}

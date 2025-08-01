import SwiftUI
import Foundation
import CoreLocation

// 1. Model cho địa chỉ
struct Address: Identifiable, Codable {
    var id = UUID()
    var locationId: String? // Thêm locationId để liên kết với API
    var street: String
    var city: String
    var state: String // Có thể sử dụng để lưu tỉnh/thành phố
    var zipCode: String
    var country: String
    var isDefault: Bool
    
    // Hàm tạo để chuyển đổi từ Location sang Address
    static func fromLocation(_ location: Location, isDefault: Bool = false) -> Address {
        return Address(
            locationId: location.locationId,
            street: location.address,
            city: location.city,
            state: "", // API không trả về state, có thể để trống
            zipCode: location.postalCode,
            country: location.country,
            isDefault: isDefault
        )
    }
}

// 2. Lớp quản lý địa chỉ toàn cục
class AddressManager: ObservableObject {
    static let shared = AddressManager()
    
    @Published var addresses: [Address] = []
    
    private init() {
        loadAddresses()
    }
    
    func addAddress(_ address: Address) {
        // Nếu địa chỉ mới được đánh dấu là mặc định, hủy trạng thái mặc định của các địa chỉ khác
        if address.isDefault {
            for i in 0..<addresses.count {
                addresses[i].isDefault = false
            }
        }
        
        addresses.append(address)
        saveAddresses()
    }
    
    // Thêm phương thức để cập nhật danh sách địa chỉ từ API
    func updateAddressesFromAPI(_ locations: [Location]) {
        // Lưu lại địa chỉ mặc định hiện tại (nếu có)
        let defaultAddressId = addresses.first(where: { $0.isDefault })?.locationId
        
        // Xóa tất cả địa chỉ hiện tại từ API (giữ lại các địa chỉ thêm thủ công)
        addresses.removeAll(where: { $0.locationId != nil })
        
        // Thêm các địa chỉ mới từ API
        for location in locations {
            let isDefault = location.locationId == defaultAddressId || (defaultAddressId == nil && addresses.isEmpty)
            let address = Address.fromLocation(location, isDefault: isDefault)
            addresses.append(address)
        }
        
        saveAddresses()
    }
    
    func updateAddress(_ address: Address) {
        if let index = addresses.firstIndex(where: { $0.id == address.id }) {
            // Nếu địa chỉ đang được cập nhật là mặc định, hủy trạng thái mặc định của các địa chỉ khác
            if address.isDefault {
                for i in 0..<addresses.count {
                    addresses[i].isDefault = false
                }
            }
            
            addresses[index] = address
            saveAddresses()
        }
    }
    
    func deleteAddress(at index: Int) {
        addresses.remove(at: index)
        saveAddresses()
    }
    
    // Thêm hàm xóa địa chỉ theo locationId
    func deleteAddressByLocationId(_ locationId: String) {
        addresses.removeAll(where: { $0.locationId == locationId })
        saveAddresses()
    }
    
    func getDefaultAddress() -> Address? {
        return addresses.first(where: { $0.isDefault })
    }
    
    // Lưu danh sách địa chỉ vào UserDefaults
    private func saveAddresses() {
        if let encoded = try? JSONEncoder().encode(addresses) {
            UserDefaults.standard.set(encoded, forKey: "savedAddresses")
        }
    }
    
    // Tải danh sách địa chỉ từ UserDefaults
    private func loadAddresses() {
        if let savedAddresses = UserDefaults.standard.data(forKey: "savedAddresses"),
           let decodedAddresses = try? JSONDecoder().decode([Address].self, from: savedAddresses) {
            self.addresses = decodedAddresses
        }
    }
}

extension AddressManager {
    // Hàm lấy danh sách địa chỉ mới từ API sau khi thêm địa chỉ
    func refreshAddressesFromAPI() {
        guard let userId = UserDefaults.standard.string(forKey: "userId") else {
            return
        }
        
        APIService.shared.request(endpoint: "Customers/\(userId)", method: "GET") { (result: Result<LoginResponse, Error>) in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    self.updateAddressesFromAPI(response.locations)
                case .failure(let error):
                    print("Không thể lấy địa chỉ từ API: \(error.localizedDescription)")
                }
            }
        }
    }
    // Thêm hàm xóa địa chỉ thông qua API với xử lý phản hồi tốt hơn
    func deleteAddressAPI(locationId: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        APIService.shared.requestWithoutResponse(endpoint: "Locations/\(locationId)", method: "DELETE") { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    // Xóa địa chỉ khỏi danh sách local
                    self.deleteAddressByLocationId(locationId)
                    completion(.success(true))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }
    
    // Thêm hàm xóa địa chỉ thông qua API với xử lý phản hồi tốt hơn
    func updateAddressAPI(address: Address, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let locationId = address.locationId,
              let customerId = UserDefaults.standard.string(forKey: "userId") else {
            completion(.failure(NSError(domain: "AddressManager", code: 400, userInfo: [NSLocalizedDescriptionKey: "Thiếu thông tin cần thiết"])))
            return
        }
        
        // Tạo request body
        let updateLocationRequest = UpdateLocationRequest(
            locationId: locationId,
            address: address.street,
            city: address.city,
            country: address.country,
            postalCode: address.zipCode,
            customerId: customerId
        )
        
        APIService.shared.requestWithoutResponse(
            endpoint: "Locations/\(locationId)",
            method: "PUT",
            body: updateLocationRequest
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    // Cập nhật địa chỉ trong danh sách local
                    self.updateAddress(address)
                    completion(.success(true))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }
}


// Model cho request cập nhật địa chỉ
struct UpdateLocationRequest: Codable {
    let locationId: String
    let address: String
    let city: String
    let country: String
    let postalCode: String
    let customerId: String
}

// Response rỗng cho các API không trả về dữ liệu
struct EmptyResponse: Codable {}

// 3. Màn hình thêm địa chỉ
struct AddAddressView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = AddressViewModel()
    @StateObject private var addressManager = AddressManager.shared
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @State private var showingMapPicker = false
    @State private var locationDetails: (coordinate: CLLocationCoordinate2D, address: String, city: String, country: String, postalCode: String)?
    
    // Thêm biến để xác định mode (thêm mới hay cập nhật)
    var addressToEdit: Address?
    
    init(addressToEdit: Address? = nil) {
        self.addressToEdit = addressToEdit
        _viewModel = StateObject(wrappedValue: AddressViewModel(address: addressToEdit))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Thông tin địa chỉ")) {
                    TextField("Địa chỉ", text: $viewModel.street)
                        .autocapitalization(.words)
                    
                    TextField("Quận/Huyện", text: $viewModel.city)
                        .autocapitalization(.words)
                    
                    TextField("Tỉnh/Thành phố", text: $viewModel.state)
                        .autocapitalization(.words)
                    
                    TextField("Mã bưu điện", text: $viewModel.zipCode)
                        .keyboardType(.numberPad)
                    
                    TextField("Quốc gia", text: $viewModel.country)
                        .autocapitalization(.words)
                    
                    // Button để mở màn hình chọn vị trí trên bản đồ
                    Button(action: {
                        showingMapPicker = true
                    }) {
                        HStack {
                            Image(systemName: "map")
                            Text("Chọn vị trí trên bản đồ")
                        }
                    }
                }
                
                Section {
                    Toggle("Đặt làm địa chỉ mặc định", isOn: $viewModel.isDefault)
                }
                
                Section {
                    Button(action: addressToEdit == nil ? saveAddress : updateAddress) {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                        } else {
                            Text(addressToEdit == nil ? "Lưu địa chỉ" : "Cập nhật địa chỉ")
                                .frame(maxWidth: .infinity)
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.validateForm() ? Color.blue : Color.gray)
                    .cornerRadius(10)
                    .disabled(!viewModel.validateForm() || isLoading)
                }
            }
            .navigationTitle(addressToEdit == nil ? "Thêm địa chỉ mới" : "Cập nhật địa chỉ")
            .navigationBarItems(
                leading: Button("Hủy") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text("Thông báo"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK")) {
                        if alertMessage.contains("thành công") {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                )
            }
            .sheet(isPresented: $showingMapPicker) {
                MapLocationPickerView(onLocationSelected: { coordinate, locationDetails in
                    // Xử lý khi người dùng chọn vị trí từ bản đồ
                    parseAndFillAddressFromMap(coordinate, locationDetails)
                })
            }
        }
    }
    
    // Hàm phân tích địa chỉ từ map và điền vào form
    private func parseAndFillAddressFromMap(_ coordinate: CLLocationCoordinate2D, _ locationDetails: (street: String, city: String, state: String, country: String, postalCode: String)) {
        viewModel.street = locationDetails.street
        viewModel.city = locationDetails.city
        viewModel.state = locationDetails.state
        viewModel.country = locationDetails.country
        viewModel.zipCode = locationDetails.postalCode
    }
    
    // Hàm cập nhật địa chỉ
    private func updateAddress() {
        guard let addressToEdit = addressToEdit, let locationId = addressToEdit.locationId else {
            alertMessage = "Không thể cập nhật: thiếu thông tin địa chỉ"
            showingAlert = true
            return
        }
        
        isLoading = true
        
        // Tạo địa chỉ mới từ viewModel
        let updatedAddress = Address(
            id: addressToEdit.id,
            locationId: addressToEdit.locationId,
            street: viewModel.street,
            city: viewModel.city,
            state: viewModel.state,
            zipCode: viewModel.zipCode,
            country: viewModel.country,
            isDefault: viewModel.isDefault
        )
        
        // Gọi API để cập nhật địa chỉ
        addressManager.updateAddressAPI(address: updatedAddress) { result in
            DispatchQueue.main.async {
                isLoading = false
                
                switch result {
                case .success(_):
                    alertMessage = "Cập nhật địa chỉ thành công!"
                    showingAlert = true
                    
                case .failure(let error):
                    alertMessage = "Không thể cập nhật địa chỉ: \(error.localizedDescription)"
                    showingAlert = true
                }
            }
        }
    }
    
    
    
    private func saveAddress() {
        isLoading = true
        
        // Tạo request để gửi lên API
        let createLocationRequest = CreateLocationRequest(
            address: viewModel.street,
            city: viewModel.city,
            country: viewModel.country,
            postalCode: viewModel.zipCode,
            customerId: viewModel.customerId
        )
        
        // Gọi API để tạo location mới
        APIService.shared.request(
            endpoint: "Locations",
            method: "POST",
            body: createLocationRequest
        ) { (result: Result<CreateLocationResponse, Error>) in
            DispatchQueue.main.async {
                isLoading = false
                
                switch result {
                case .success(let response):
                    // Thêm địa chỉ mới vào AddressManager
                    let newAddress = Address(
                        locationId: response.locationId,
                        street: response.address,
                        city: response.city,
                        state: viewModel.state, // API không có state, lấy từ form
                        zipCode: response.postalCode,
                        country: response.country,
                        isDefault: viewModel.isDefault
                    )
                    
                    addressManager.addAddress(newAddress)
                    alertMessage = "Thêm địa chỉ mới thành công!"
                    showingAlert = true
                    
                case .failure(let error):
                    alertMessage = "Không thể thêm địa chỉ: \(error.localizedDescription)"
                    showingAlert = true
                }
            }
        }
    }
}

// 4. ViewModel cho AddAddressView
class AddressViewModel: ObservableObject {
    @Published var street: String = ""
    @Published var city: String = ""
    @Published var state: String = ""
    @Published var zipCode: String = ""
    @Published var country: String = ""
    @Published var isDefault: Bool = false
    @Published var customerId: String = ""
    
    init(address: Address? = nil) {
        // Lấy customerId từ UserDefaults (đã lưu sau khi đăng nhập)
        customerId = UserDefaults.standard.string(forKey: "userId") ?? ""
        
        // Nếu có địa chỉ được truyền vào, điền vào form
        if let address = address {
            street = address.street
            city = address.city
            state = address.state
            zipCode = address.zipCode
            country = address.country
            isDefault = address.isDefault
        }
    }
    
    func validateForm() -> Bool {
        return !street.isEmpty && !city.isEmpty && !state.isEmpty && !zipCode.isEmpty && !country.isEmpty && !customerId.isEmpty
    }
}

// 5. Màn hình quản lý địa chỉ (danh sách)
struct AddressListView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var addressManager = AddressManager.shared
    @State private var showingAddAddress = false
    @State private var showingEditAddress = false
    @State private var selectedAddress: Address? = nil
    @State private var showingDeleteAlert = false
    @State private var addressToDelete: Address? = nil
    @State private var isLoading = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                List {
                    if addressManager.addresses.isEmpty {
                        Text("Bạn chưa có địa chỉ nào")
                            .foregroundColor(.gray)
                            .padding()
                    } else {
                        ForEach(addressManager.addresses) { address in
                            AddressRow(address: address)
                                .onTapGesture {
                                    selectedAddress = address
                                    showingEditAddress = true
                                }
                                .swipeActions(edge: .trailing) {
                                    if address.locationId != nil {
                                        Button(role: .destructive) {
                                            addressToDelete = address
                                            showingDeleteAlert = true
                                        } label: {
                                            Label("Xóa", systemImage: "trash")
                                        }
                                    }
                                }
                        }
                    }
                }
                
                if isLoading {
                    Color.black.opacity(0.3)
                        .edgesIgnoringSafeArea(.all)
                    
                    VStack {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                            .scaleEffect(1.5)
                        
                        Text("Đang xử lý...")
                            .foregroundColor(.white)
                            .padding(.top)
                    }
                    .padding()
                    .background(Color.secondary.opacity(0.7))
                    .cornerRadius(10)
                }
            }
            .navigationTitle("Địa chỉ của tôi")
            .navigationBarItems(
                leading: Button("Đóng") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button(action: {
                    showingAddAddress = true
                }) {
                    Image(systemName: "plus")
                }
            )
            .sheet(isPresented: $showingAddAddress) {
                AddAddressView()
            }
            .sheet(isPresented: $showingEditAddress) {
                if let address = selectedAddress {
                    AddAddressView(addressToEdit: address)
                }
            }
            .alert("Xác nhận xóa", isPresented: $showingDeleteAlert) {
                Button("Hủy", role: .cancel) {}
                Button("Xóa", role: .destructive) {
                    deleteAddress()
                }
            } message: {
                Text("Bạn có chắc chắn muốn xóa địa chỉ này?")
            }
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text("Thông báo"),
                    message: Text(alertMessage),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
    
    private func deleteAddress() {
        guard let address = addressToDelete, let locationId = address.locationId else {
            return
        }
        
        isLoading = true
        
        addressManager.deleteAddressAPI(locationId: locationId) { result in
            DispatchQueue.main.async {
                isLoading = false
                
                switch result {
                case .success(_):
                    alertMessage = "Xóa địa chỉ thành công!"
                    showingAlert = true
                    
                case .failure(let error):
                    alertMessage = "Không thể xóa địa chỉ: \(error.localizedDescription)"
                    showingAlert = true
                }
            }
        }
    }
}

// Component hiển thị từng hàng địa chỉ
struct AddressRow: View {
    let address: Address
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(address.street)
                    .font(.headline)
                
                if address.isDefault {
                    Text("Mặc định")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue)
                        .cornerRadius(4)
                }
                
                // Hiển thị badge cho địa chỉ từ API
                if address.locationId != nil {
                    Text("API")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.green)
                        .cornerRadius(4)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            
            Text("\(address.city), \(address.state) \(address.zipCode)")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Text(address.country)
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 4)
    }
}

struct AddAddressView_Previews: PreviewProvider {
    static var previews: some View {
        AddAddressView()
    }
}

struct AddressListView_Previews: PreviewProvider {
    static var previews: some View {
        AddressListView()
    }
}

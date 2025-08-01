import SwiftUI
import MapKit

struct MapLocationPickerView: View {
    // Khởi tạo region với vị trí mặc định
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 10.823857634126995, longitude: 106.62966379950403),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    @State private var selectedLocation: CLLocationCoordinate2D?
    @State private var locationName: String = "Đang tìm địa điểm..."
    @State private var isSearching: Bool = false
    @State private var searchText: String = ""
    @State private var searchResults: [MKMapItem] = []
    @State private var showingConfirmation = false
    @State private var isInitialLocationSet = false
    
    // Thông tin chi tiết về địa chỉ
    @State private var addressDetails: (street: String, city: String, state: String, country: String, postalCode: String) = ("", "", "", "", "")
    
    @StateObject private var locationManager = LocationManager()
    @Environment(\.presentationMode) var presentationMode
    
    // Callback được cập nhật để truyền thêm thông tin chi tiết
    var onLocationSelected: ((CLLocationCoordinate2D, (street: String, city: String, state: String, country: String, postalCode: String)) -> Void)?
    
    var body: some View {
        ZStack {
            // Map view
            Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: selectedLocation.map { [MapAnnotation(coordinate: $0)] } ?? []) { item in
                MapMarker(coordinate: item.coordinate, tint: .red)
            }
            .edgesIgnoringSafeArea(.all)
            .onTapGesture { location in
                let coordinates = convertTapToCoordinate(location)
                selectedLocation = coordinates
                region.center = coordinates
                fetchLocationName(for: coordinates)
            }
            .onAppear {
                locationManager.requestLocationPermission()
            }
            
            // Overlay cho vị trí đã chọn
            if selectedLocation != nil {
                VStack {
                    Spacer()
                    
                    VStack(spacing: 10) {
                        Text(locationName)
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        if isSearching {
                            ProgressView()
                                .padding(.vertical, 5)
                        }
                        
                        HStack {
                            Button("Chọn vị trí này") {
                                if let location = selectedLocation {
                                    // Gọi callback để truyền dữ liệu chi tiết về màn hình trước
                                    onLocationSelected?(location, addressDetails)
                                    presentationMode.wrappedValue.dismiss()
                                }
                            }
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            
                            Button("Hủy") {
                                presentationMode.wrappedValue.dismiss()
                            }
                            .padding()
                            .background(Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
                    .shadow(radius: 5)
                    .padding()
                }
            }
            
            // Thanh tìm kiếm và kết quả
            VStack {
                SearchBar(text: $searchText, onSearchButtonClicked: performSearch)
                    .padding()
                
                if !searchResults.isEmpty {
                    List {
                        ForEach(searchResults, id: \.self) { item in
                            Button(action: {
                                selectSearchResult(item)
                            }) {
                                VStack(alignment: .leading) {
                                    Text(item.name ?? "Địa điểm không tên")
                                        .font(.headline)
                                    if let address = item.placemark.thoroughfare {
                                        Text(address)
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                        }
                    }
                    .frame(height: min(CGFloat(searchResults.count * 60), 300))
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                }
                
                Spacer()
            }
            
            // Các nút điều hướng bản đồ
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 20) {
                        Button(action: { getCurrentLocation() }) {
                            VStack {
                                Image(systemName: "location.fill")
                                    .padding()
                                    .background(Color.white)
                                    .clipShape(Circle())
                                    .shadow(radius: 3)
                                
                                Text("Vị trí của tôi")
                                    .font(.caption)
                                    .foregroundColor(.black)
                            }
                        }
                        
                        Button(action: {
                            let newSpan = MKCoordinateSpan(
                                latitudeDelta: region.span.latitudeDelta * 0.5,
                                longitudeDelta: region.span.longitudeDelta * 0.5
                            )
                            region.span = newSpan
                        }) {
                            Image(systemName: "plus")
                                .padding()
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 3)
                        }
                        
                        Button(action: {
                            let newSpan = MKCoordinateSpan(
                                latitudeDelta: region.span.latitudeDelta * 2.0,
                                longitudeDelta: region.span.longitudeDelta * 2.0
                            )
                            region.span = newSpan
                        }) {
                            Image(systemName: "minus")
                                .padding()
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 3)
                        }
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationBarTitle("Chọn vị trí", displayMode: .inline)
        .alert(isPresented: $locationManager.showPermissionAlert) {
            Alert(
                title: Text("Quyền truy cập vị trí"),
                message: Text("Để sử dụng tính năng vị trí, vui lòng cho phép ứng dụng truy cập vị trí của bạn trong cài đặt thiết bị."),
                primaryButton: .default(Text("Đi đến Cài đặt"), action: {
                    if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsURL)
                    }
                }),
                secondaryButton: .cancel()
            )
        }
        .onReceive(locationManager.$userLocation) { location in
            if let location = location, !isInitialLocationSet {
                region.center = location
                selectedLocation = location
                fetchLocationName(for: location)
                isInitialLocationSet = true
            }
        }
    }
    
    // Chuyển đổi vị trí tap trên màn hình thành tọa độ bản đồ
    private func convertTapToCoordinate(_ location: CGPoint) -> CLLocationCoordinate2D {
        return region.center
    }
    
    // Lấy tên địa điểm từ tọa độ - cập nhật để lưu chi tiết địa chỉ
    private func fetchLocationName(for coordinate: CLLocationCoordinate2D) {
        isSearching = true
        locationName = "Đang tìm địa điểm..."
        
        let geocoder = CLGeocoder()
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            isSearching = false
            
            if let error = error {
                locationName = "Không thể xác định địa điểm: \(error.localizedDescription)"
                return
            }
            
            guard let placemark = placemarks?.first else {
                locationName = "Không tìm thấy thông tin địa điểm"
                return
            }
            
            var addressComponents: [String] = []
            
            // Lưu chi tiết địa chỉ để truyền về AddAddressView
            var street = ""
            var city = ""
            var state = ""
            var country = ""
            var postalCode = ""
            
            // Xây dựng tên đường/số nhà
            if let name = placemark.name {
                addressComponents.append(name)
                street = name
            }
            
            if let thoroughfare = placemark.thoroughfare {
                if !street.contains(thoroughfare) {
                    street = street.isEmpty ? thoroughfare : "\(street), \(thoroughfare)"
                }
                if !addressComponents.contains(thoroughfare) {
                    addressComponents.append(thoroughfare)
                }
            }
            
            if let subThoroughfare = placemark.subThoroughfare, !street.contains(subThoroughfare) {
                street = "\(subThoroughfare) \(street)"
            }
            
            // Xây dựng quận/huyện
            if let subLocality = placemark.subLocality {
                city = subLocality
                addressComponents.append(subLocality)
            } else if let locality = placemark.locality {
                city = locality
                addressComponents.append(locality)
            }
            
            // Xây dựng tỉnh/thành phố
            if let administrativeArea = placemark.administrativeArea {
                state = administrativeArea
                addressComponents.append(administrativeArea)
            }
            
            // Lấy quốc gia
            if let countryName = placemark.country {
                country = countryName
                addressComponents.append(countryName)
            }
            
            // Lấy mã bưu điện
            if let postalCodeValue = placemark.postalCode {
                postalCode = postalCodeValue
            }
            
            // Cập nhật biến địa chỉ chi tiết
            addressDetails = (
                street: street,
                city: city,
                state: state,
                country: country,
                postalCode: postalCode
            )
            
            locationName = addressComponents.joined(separator: ", ")
            
            if locationName.isEmpty {
                locationName = "Vị trí: \(coordinate.latitude), \(coordinate.longitude)"
            }
        }
    }
    
    // Thực hiện tìm kiếm địa điểm
    private func performSearch() {
        if searchText.isEmpty {
            searchResults = []
            return
        }
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText
        request.region = region
        
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let error = error {
                print("Lỗi tìm kiếm: \(error.localizedDescription)")
                return
            }
            
            if let response = response {
                searchResults = response.mapItems
            }
        }
    }
    
    // Chọn kết quả tìm kiếm - cập nhật để lưu chi tiết địa chỉ
    private func selectSearchResult(_ mapItem: MKMapItem) {
        let coordinate = mapItem.placemark.coordinate
        selectedLocation = coordinate
        region.center = coordinate
        
        // Lưu chi tiết địa chỉ
        var street = ""
        var city = ""
        var state = ""
        var country = ""
        var postalCode = ""
        
        // Tên địa điểm
        if let name = mapItem.name {
            street = name
        }
        
        // Số nhà và đường
        if let thoroughfare = mapItem.placemark.thoroughfare {
            if !street.contains(thoroughfare) {
                street = street.isEmpty ? thoroughfare : "\(street), \(thoroughfare)"
            }
        }
        
        // Quận/huyện
        if let subLocality = mapItem.placemark.subLocality {
            city = subLocality
        } else if let locality = mapItem.placemark.locality {
            city = locality
        }
        
        // Tỉnh/thành phố
        if let administrativeArea = mapItem.placemark.administrativeArea {
            state = administrativeArea
        }
        
        // Quốc gia
        if let countryName = mapItem.placemark.country {
            country = countryName
        }
        
        // Mã bưu điện
        if let postalCodeValue = mapItem.placemark.postalCode {
            postalCode = postalCodeValue
        }
        
        // Cập nhật biến địa chỉ chi tiết
        addressDetails = (
            street: street,
            city: city,
            state: state,
            country: country,
            postalCode: postalCode
        )
        
        // Cập nhật tên địa điểm hiển thị
        var addressComponents: [String] = []
        if !street.isEmpty { addressComponents.append(street) }
        if !city.isEmpty { addressComponents.append(city) }
        if !state.isEmpty { addressComponents.append(state) }
        if !country.isEmpty { addressComponents.append(country) }
        
        locationName = addressComponents.joined(separator: ", ")
        
        if locationName.isEmpty {
            locationName = "Vị trí được chọn"
        }
        
        searchResults = []
        searchText = ""
    }
    
    // Lấy vị trí hiện tại của người dùng
    private func getCurrentLocation() {
        if locationManager.authorizationStatus == .authorizedWhenInUse ||
           locationManager.authorizationStatus == .authorizedAlways {
            if let location = locationManager.userLocation {
                region.center = location
                selectedLocation = location
                fetchLocationName(for: location)
            } else {
                locationManager.requestLocation()
            }
        } else {
            locationManager.requestLocationPermission()
        }
    }
}

// LocationManager class to handle location services
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    
    @Published var userLocation: CLLocationCoordinate2D?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var showPermissionAlert = false
    
    override init() {
        super.init()
        self.locationManager.delegate = self
        self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func requestLocation() {
        locationManager.requestLocation()
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        case .denied, .restricted:
            showPermissionAlert = true
        default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last {
            userLocation = location.coordinate
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
}

// Cấu trúc phụ trợ cho annotation
struct MapAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
}

// Thanh tìm kiếm tùy chỉnh
struct SearchBar: View {
    @Binding var text: String
    var onSearchButtonClicked: () -> Void
    
    var body: some View {
        HStack {
            TextField("Tìm kiếm địa điểm", text: $text)
                .padding(8)
                .padding(.horizontal, 25)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                .overlay(
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 8)
                        
                        if !text.isEmpty {
                            Button(action: {
                                self.text = ""
                            }) {
                                Image(systemName: "multiply.circle.fill")
                                    .foregroundColor(.gray)
                                    .padding(.trailing, 8)
                            }
                        }
                    }
                )
                .onSubmit {
                    onSearchButtonClicked()
                }
            
            if !text.isEmpty {
                Button("Tìm") {
                    onSearchButtonClicked()
                }
                .padding(.trailing, 10)
                .transition(.move(edge: .trailing))
                .animation(.default, value: text)
            }
        }
    }
}

// Cấu trúc để xem trước trong SwiftUI
struct MapLocationPickerView_Previews: PreviewProvider {
    static var previews: some View {
        MapLocationPickerView()
    }
}

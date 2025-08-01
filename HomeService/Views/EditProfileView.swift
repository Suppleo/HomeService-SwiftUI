import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var showingDeleteConfirmation = false
    @Binding var profileImage: UIImage?
    @State private var fullName: String = "Guest"
    @State private var email: String = "mguyenvana@example.com"
    @State private var phoneNumber: String = "0123456789"
    
    // Navigation state to control going back to LoginView
    @State private var navigateToLogin = false
    
    // Thêm biến state để kiểm soát việc hiển thị màn hình địa chỉ
    @State private var isShowingAddressList = false
    
    @State private var selectedImage: UIImage?
    @State private var isShowingImagePicker = false
    
    // Theo dõi AddressManager để cập nhật UI khi địa chỉ thay đổi
    @StateObject private var addressManager = AddressManager.shared
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 30) {
                        ZStack(alignment: .bottomTrailing) {
                            if let image = selectedImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 140, height: 140)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 140, height: 140)
                                    .clipShape(Circle())
                            }
                            
                            Button(action: {
                                isShowingImagePicker = true
                            }) {
                                Image(systemName: "camera.fill")
                                    .foregroundColor(.white)
                                    .padding(10)
                                    .background(Color.gray.opacity(0.8))
                                    .clipShape(Circle())
                            }
                            .offset(x: 5, y: 5)
                        }
                        .padding(.top, 30)
                        .padding(.bottom, 20)
                        
                        // Tên đầy đủ
                        VStack(alignment: .leading, spacing: 10) {
                            Text("First and last name")
                                .font(.headline)
                                .foregroundColor(.gray)
                            
                            TextField("", text: $fullName)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal)
                        
                        // Email
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Email for receipt")
                                .font(.headline)
                                .foregroundColor(.gray)
                            
                            TextField("", text: $email)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal)
                        
                        // Số điện thoại
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Phone number")
                                .font(.headline)
                                .foregroundColor(.gray)
                            
                            TextField("", text: $phoneNumber)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal)
                        
                        // Phần địa chỉ giao hàng
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Shipping Address")
                                .font(.headline)
                                .foregroundColor(.gray)
                            
                            // Hiển thị địa chỉ mặc định nếu có
                            if let defaultAddress = addressManager.getDefaultAddress() {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(defaultAddress.street)
                                        .font(.subheadline)
                                    
                                    Text("\(defaultAddress.city), \(defaultAddress.state) \(defaultAddress.zipCode)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    
                                    Text(defaultAddress.country)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                            }
                            
                            
                            Button(action: {
                                isShowingAddressList = true
                            }) {
                                HStack {
                                    Image(systemName: "mappin.and.ellipse")
                                        .foregroundColor(.blue)
                                    
                                    Text(addressManager.addresses.isEmpty ? "Add Address" : "Manage Addresses")
                                        .foregroundColor(.blue)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal)
                        
                        Spacer()
                        
                        Button(action: {
                            showingDeleteConfirmation = true
                        }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                    .foregroundColor(.gray)
                                
                                Text("Delete account")
                                    .foregroundColor(.gray)
                            }
                            .padding()
                        }
                        
                        Spacer()
                    }
                }
                
                Button(action: {
                    updateProfile()
                }) {
                    Text("Save")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(10)
                        .padding()
                }
            }
            .onAppear {
                if let savedFullName = SessionManager.shared.fullName {
                    fullName = savedFullName
                }
                
                if let savedEmail = SessionManager.shared.email {
                    email = savedEmail
                }
                
                if let savedPhoneNumber = SessionManager.shared.phoneNumeber {
                    phoneNumber = savedPhoneNumber
                }
                
                // Kiểm tra nếu có profileImage từ binding, thì cập nhật selectedImage
                if let boundImage = profileImage {
                    selectedImage = boundImage
                }
            }
            .onChange(of: selectedImage) { newImage in
                if let image = newImage {
                    // Cập nhật profileImage binding để truyền ngược lại cho AccountView
                    profileImage = image
                }
            }
            .background(Color.white.edgesIgnoringSafeArea(.all))
            .navigationBarTitle("Edit Profile", displayMode: .inline)
            .navigationBarItems(leading: Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.black)
            })
            .alert(isPresented: $showingDeleteConfirmation) {
                Alert(
                    title: Text("Delete Account"),
                    message: Text("Are you sure you want to delete your account? This action cannot be undone."),
                    primaryButton: .destructive(Text("Delete")) {
                        // Call API to delete the account
                        deleteAccount()
                    },
                    secondaryButton: .cancel()
                )
            }
            .sheet(isPresented: $isShowingImagePicker) {
                ImagePicker(selectedImage: $selectedImage)
            }
            // Hiển thị màn hình quản lý danh sách địa chỉ
            .sheet(isPresented: $isShowingAddressList) {
                AddressListView()
            }
            .onAppear {
                loadUserProfile()
            }
            // Navigation link to LoginView (hidden, activated programmatically)
            .background(
                NavigationLink(
                    destination: Login(),
                    isActive: $navigateToLogin,
                    label: { EmptyView() }
                )
            )
        }
    }
    
    private func loadUserProfile() {
        if let userData = UserDefaults.standard.data(forKey: "loggedInUser"),
           let user = try? JSONDecoder().decode(UserPF.self, from: userData) {
            self.fullName = user.fullName ?? fullName
            self.email = user.email ?? email
            self.phoneNumber = user.phoneNumber ?? phoneNumber
        } else {
            // In ra thông báo nếu không có dữ liệu trong UserDefaults
            print("Không có dữ liệu người dùng trong UserDefaults")
        }
    }
    
    private func updateProfile() {
        // Đảm bảo có userId từ SessionManager
        guard let userId = SessionManager.shared.userId else {
            print("Không thể cập nhật hồ sơ: Không tìm thấy User ID")
            return
        }
        
        // Tạo body request chỉ với các trường cần cập nhật
        let updateData: [String: Any] = [
            "userId": userId,
            "fullName": fullName,
            "email": email,
            "phoneNumber": phoneNumber
        ]
        
        // Chuyển đổi body thành JSON data
        guard let jsonData = try? JSONSerialization.data(withJSONObject: updateData) else {
            print("Không thể tạo JSON data")
            return
        }
        
        // Tạo URL request
        let endpoint = "https://monkey5-backend.onrender.com/api/Customers/\(userId)"
        guard let url = URL(string: endpoint) else {
            print("URL không hợp lệ")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.httpBody = jsonData
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Thực hiện request
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Cập nhật hồ sơ thất bại: \(error.localizedDescription)")
                    return
                }
                
                // Kiểm tra HTTP response status code
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode >= 200 && httpResponse.statusCode < 300 {
                        // Cập nhật thành công - lưu thông tin mới vào SessionManager
                        print("Hồ sơ đã được cập nhật thành công")
                        SessionManager.shared.fullName = fullName
                        SessionManager.shared.email = email
                        SessionManager.shared.phoneNumeber = phoneNumber
                        
                        // Đóng màn hình EditProfile
                        presentationMode.wrappedValue.dismiss()
                    } else {
                        print("Server trả về mã lỗi: \(httpResponse.statusCode)")
                    }
                }
            }
        }.resume()
    }
    
    private func deleteAccount() {
        // Đảm bảo có userId từ SessionManager
        guard let userId = SessionManager.shared.userId else {
            print("Không thể xóa tài khoản: Không tìm thấy User ID")
            return
        }
        
        // Tạo URL request để xóa tài khoản
        let endpoint = "https://monkey5-backend.onrender.com/api/Customers/\(userId)"
        guard let url = URL(string: endpoint) else {
            print("URL không hợp lệ")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        // Thực hiện request
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Xóa tài khoản thất bại: \(error.localizedDescription)")
                    return
                }
                
                // Kiểm tra HTTP response status code
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode >= 200 && httpResponse.statusCode < 300 {
                        // Xóa thành công - xóa dữ liệu phiên và chuyển đến màn hình đăng nhập
                        print("Tài khoản đã được xóa thành công")
                        SessionManager.shared.clearSession()
                        self.navigateToLogin = true
                    } else {
                        print("Server trả về mã lỗi: \(httpResponse.statusCode)")
                    }
                }
            }
        }.resume()
    }
}

// Chọn ảnh từ thư viện
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.presentationMode.wrappedValue.dismiss()
            
            guard let provider = results.first?.itemProvider else { return }
            
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    DispatchQueue.main.async {
                        self.parent.selectedImage = image as? UIImage
                    }
                }
            }
        }
    }
}

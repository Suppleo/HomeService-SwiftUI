import SwiftUI

struct ChildCareView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject var model = ChildCareModel()
    @State private var showWorkingTimeView = false
    @StateObject private var addressManager = AddressManager.shared
    @State private var isShowingAddressList = false
    @State private var selectedAddress: Address?
    
    // Kiểm tra xem form đã hoàn chỉnh chưa
    var isFormComplete: Bool {
        return model.childCount > 0 && !model.selectedDuration.isEmpty
    }
    
    var body: some View {
        VStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Phần địa điểm đã được cập nhật
                    Button(action: {
                        isShowingAddressList = true
                    }) {
                        HStack {
                            Button(action: {
                                presentationMode.wrappedValue.dismiss()
                            }) {
                                Image(systemName: "chevron.backward")
                                    .foregroundColor(.black)
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .clipShape(Circle())
                            }
                            
                            Image(systemName: "location.fill")
                                .foregroundColor(.red)
                            
                            VStack(alignment: .leading) {
                                Text(selectedAddress?.street ?? "No address selected")
                                    .fontWeight(.medium)
                                    .lineLimit(1)
                                
                                if let address = selectedAddress {
                                    Text("\(address.city), \(address.state)...")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .lineLimit(1)
                                } else {
                                    Text("Select an address")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(.red)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal)
                    
                    // Phần chọn số lượng trẻ em
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Number of Children")
                            .font(.headline)
                        
                        ChildCounterView(count: $model.childCount)
                        
                        PriceWarningBanner()
                    }
                    .padding(.horizontal)
                    
                    // Phần chọn thời gian
                    DurationSelectionView(selectedDuration: $model.selectedDuration)
                        .padding(.horizontal)
                    
                    // Phần ghi chú
                    ServiceNoteView()
                        .padding(.horizontal)
                }
                .padding(.vertical)
            }
            
            // Phần chân trang
            if isFormComplete {
                VStack {
                    Divider()
                    HStack {
                        VStack(alignment: .leading) {
                            Text(selectedAddress?.street ?? "No address selected")
                                .font(.headline)
                            if let address = selectedAddress {
                                Text("\(address.city), \(address.state) \(address.zipCode)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            } else {
                                Text("Select an address")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        Spacer()
                        
                        Text("Update")
                            .foregroundColor(.green)
                    }
                    .padding()
                    
                    Button(action: {
                        showWorkingTimeView = true
                    }) {
                        HStack {
                            Text(model.calculatedPrice)
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Text("Next")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                    .padding()
                }
            }
        }
//        .navigationTitle("Child Care")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $isShowingAddressList) {
            AddressSelectionView(selectedAddress: $selectedAddress, isPresented: $isShowingAddressList)
        }
        .fullScreenCover(isPresented: $showWorkingTimeView) {
            WorkingTimeView(model: model)
                .onAppear {
                    model.selectedAddress = selectedAddress
                }
        }
        .onAppear {
            // Set default address when view appears
            if selectedAddress == nil {
                selectedAddress = addressManager.getDefaultAddress()
            }
        }
    }
}

// Components (keep all these components in the same file)
struct ChildCounterView: View {
    @Binding var count: Int
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                CounterButton(systemImage: "minus", action: {
                    if count > 0 {
                        count -= 1
                    }
                })
                .frame(width: geometry.size.width * 0.25)
                
                Text("\(count)")
                    .font(.title)
                    .frame(width: geometry.size.width * 0.5)
                    .background(Color.white)
                
                CounterButton(systemImage: "plus", action: {
                    count += 1
                })
                .frame(width: geometry.size.width * 0.25)
            }
            .frame(width: geometry.size.width, height: 60)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
        .frame(height: 60)
    }
}

//struct CounterButton: View {
//    let systemImage: String
//    let action: () -> Void
//    
//    var body: some View {
//        Button(action: action) {
//            Image(systemName: systemImage)
//                .foregroundColor(.white)
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//                .background(Color.orange)
//        }
//    }
//}

struct PriceWarningBanner: View {
    var body: some View {
        HStack {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .foregroundColor(.orange)
            Text("Price increases 30% for task with 2+ children")
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.yellow.opacity(0.2))
        .cornerRadius(12)
    }
}

struct DurationSelectionView: View {
    @Binding var selectedDuration: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Duration")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ], spacing: 16) {
                ForEach(Array(PricingConfig.options.keys.sorted { (hour1, hour2) in
                    let value1 = Int(hour1.components(separatedBy: " ")[0]) ?? 0
                    let value2 = Int(hour2.components(separatedBy: " ")[0]) ?? 0
                    return value1 < value2
                }), id: \.self) { duration in
                    DurationButton(
                        duration: duration,
                        price: PricingConfig.options[duration] ?? "",
                        isSelected: selectedDuration == duration
                    ) {
                        selectedDuration = duration
                    }
                }
            }
        }
    }
}

struct ServiceNoteView: View {
    var body: some View {
        HStack(alignment: .top) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(Color.green)
                .cornerRadius(20)
            
            Text("Note: The service supports up to 8 hours. If you want to book more, please book 2 tasks with close time frames.")
                .font(.subheadline)
        }
        .padding(.vertical, 8)
    }
}

struct DurationButton: View {
    let duration: String
    let price: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(duration)
                    .font(.headline)
                
                Text(price)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.orange.opacity(0.2) : Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.orange : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .foregroundColor(.black)
    }
}

// Pricing Configuration struct
struct PricingConfig {
    static let options: [String: String] = [
        "2 hours": "216,000 đ",
        "3 hours": "270,000 đ",
        "4 hours": "338,000 đ",
        "5 hours": "394,000 đ",
        "6 hours": "473,000 đ",
        "7 hours": "551,000 đ",
        "8 hours": "630,000 đ"
    ]
    
    static func calculatePrice(basePriceString: String, childCount: Int, duration: String) -> String {
        let cleanPrice = basePriceString.replacingOccurrences(of: ",", with: "").replacingOccurrences(of: " đ", with: "")
        
        guard let price = Double(cleanPrice) else { return "" }
        
        // Tăng giá 30% nếu từ 2 trẻ em trở lên
        let priceMultiplier = childCount >= 2 ? 1.3 : 1.0
        let finalPrice = price * priceMultiplier * (childCount > 2 ? Double(childCount) / 2.0 : 1.0)
        
        return String(format: "%.0f VND/%@", finalPrice, duration)
    }
}

// For preview
struct ChildCareView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ChildCareView()
        }
    }
}

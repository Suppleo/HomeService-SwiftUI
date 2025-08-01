import SwiftUI

struct PhoneNumberField: View {
    @Binding var phoneNumber: String

    var body: some View {
        HStack {
            VStack {
                Text(" ")
                    .font(.caption)
                
                Text("🇻🇳 +84")
                    .padding()
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
            }
            
            VStack {
                Text("Phone number")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                TextField("Enter your phone number", text: $phoneNumber)
                    .keyboardType(.numberPad)
                    .padding(.horizontal, 12) // Để text bên trong có khoảng cách
                    .padding(.vertical, 16) // Tăng chiều cao vùng nhập văn bản
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black, lineWidth: 0.5)
                    )
                    .frame(height: 60) // Tăng kích thước toàn bộ field
            }
//
//            TextField("Enter your phone number", text: $phoneNumber)
//                .keyboardType(.numberPad)
//                .padding(.horizontal, 12) // Để text bên trong có khoảng cách
//                .padding(.vertical, 16) // Tăng chiều cao vùng nhập văn bản
//                .background(Color.white)
//                .cornerRadius(8)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 8)
//                        .stroke(Color.black, lineWidth: 0.5)
//                )
//                .frame(height: 60) // Tăng kích thước toàn bộ field
        }
        .frame(height: 60) // Đảm bảo toàn bộ `HStack` cao hơn
    }
}


#Preview {
    PhoneNumberField(phoneNumber: .constant(""))
}


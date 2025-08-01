import SwiftUI

struct PaymentMethodView: View {
    @Environment(\.presentationMode) var presentationMode
    @Binding var selectedPaymentMethod: PaymentMethod?
    
    var body: some View {
        VStack(spacing: 0) {
            // Tiêu đề
            HStack {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                Spacer()
            }
            .padding()
            
            Text("Payment method")
                .font(.title)
                .fontWeight(.bold)
                .padding()
            
            // Danh sách phương thức thanh toán
            List(PaymentMethod.allCases, id: \.self) { method in
                HStack {
                    Image(systemName: method.icon)
                        .foregroundColor(.orange)
                    Text(method.rawValue)
                    
                    Spacer()
                    
                    if selectedPaymentMethod == method {
                        Image(systemName: "checkmark")
                            .foregroundColor(.green)
                    }
                }
                .padding(.vertical, 10)
                .onTapGesture {
                    selectedPaymentMethod = method
                    presentationMode.wrappedValue.dismiss()
                }
            }
            .listStyle(PlainListStyle())
        }
    }
}


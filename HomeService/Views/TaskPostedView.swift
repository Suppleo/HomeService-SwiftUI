import SwiftUI

struct TaskPostedView: View {
    @State private var showHomeView = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Biểu tượng check màu xanh
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 150, height: 150)
                .foregroundColor(.green)
            
            Text("Your task is successfully posted.")
                .font(.headline)
            
            Text("You have successfully posted the Task. You can check for details on the Activity menu.")
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
                .padding()
            
            // Nút quay về trang chủ
            Spacer()
            Button(action: {
                // Hiển thị MainView bằng fullScreenCover
                showHomeView = true
            }) {
                Text("Back to homepage")
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
        .fullScreenCover(isPresented: $showHomeView) {
            Main() // Sử dụng MainView thay vì HomeView
        }
    }
}

#Preview {
    TaskPostedView()
}

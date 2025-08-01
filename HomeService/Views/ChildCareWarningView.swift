//
//  ChildCareWarningView.swift
//  HomeService
//

import SwiftUI

struct ChildCareWarningView: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    isPresented = false
                }
            
            VStack(spacing: 20) {
                // Hình đại diện cảnh báo
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 120, height: 120)
                    
                    Image(systemName: "bubble.left.fill")
                        .resizable()
                        .foregroundColor(.orange)
                        .frame(width: 80, height: 70)
                    
                    Text("🙁")
                        .font(.system(size: 40))
                        .offset(x: 0, y: -5)
                }
                
                // Nội dung cảnh báo
                VStack(alignment: .leading, spacing: 15) {
                    Text("bTaskee can not support to:")
                        .font(.title3)
                        .fontWeight(.bold)
                    
                    Text("- Children with autism.")
                        .font(.body)
                    
                    Text("- Children with psychological disorders.")
                        .font(.body)
                    
                    Text("- Children with hearing and visual impairments.")
                        .font(.body)
                }
                .padding(.horizontal)
                
                // Nút đóng
                Button(action: {
                    isPresented = false
                }) {
                    Image(systemName: "xmark")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding(20)
                        .background(Circle().fill(Color.orange))
                }
                .padding(.top, 10)
                .offset(y: 20)
            }
            .padding(30)
            .background(Color.white.opacity(0.95))
            .cornerRadius(20)
            .padding(.horizontal, 30)
        }
    }
}

struct ChildCareWarningView_Previews: PreviewProvider {
    static var previews: some View {
        ChildCareWarningView(isPresented: .constant(true))
    }
}

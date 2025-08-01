//
//  OnDemandCleaningView.swift
//  HomeService
//
//  Created by umtlab03im03 on 20/3/25.
//

import SwiftUI

struct OnDemandCleaningView: View {
    @State private var selectedDuration = "3 hours"
    @State private var isPremiumSelected = false
    @State private var prioritizeFavoriteTasks = true
    @State private var hasHousePets = false
    @State private var manuallyChooseTasker = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Phần địa chỉ
                HStack {
                    Image(systemName: "location.fill")
                        .foregroundColor(.red)
                    
                    VStack(alignment: .leading) {
                        Text("QQ7G+4WV Đường C")
                            .fontWeight(.medium)
                        Text("QQ7G+4WV, Đường C, Phường Thạ...")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .foregroundColor(.red)
                }
                .padding(.horizontal)
                
                // Phần Duration
                Text("Duration")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                Text("Please estimate the exact area for cleaning")
                    .foregroundColor(.gray)
                    .padding(.horizontal)
                
                // 2 hours option
                Button(action: {
                    selectedDuration = "2 hours"
                }) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("2 hours")
                            .font(.title3)
                            .fontWeight(.medium)
                        
                        Text("Maximum 55m² or 2 rooms")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(selectedDuration == "2 hours" ? Color.gray.opacity(0.1) : Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // 3 hours option
                Button(action: {
                    selectedDuration = "3 hours"
                }) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("3 hours")
                            .font(.title3)
                            .fontWeight(.medium)
                        
                        Text("Maximum 85m² or 3 rooms")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(selectedDuration == "3 hours" ? Color.orange.opacity(0.1) : Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(selectedDuration == "3 hours" ? Color.orange : Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // 4 hours option
                Button(action: {
                    selectedDuration = "4 hours"
                }) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("4 hours")
                            .font(.title3)
                            .fontWeight(.medium)
                        
                        Text("Maximum 105m² or 4 rooms")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(selectedDuration == "4 hours" ? Color.gray.opacity(0.1) : Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // Note
                HStack(alignment: .top, spacing: 10) {
                    Text("*Note:")
                        .fontWeight(.medium)
                    Text("we only service up to 4h. If you need more than 4h, please book")
                    Button(action: {
                        // Action for deep cleaning
                    }) {
                        Text("Deep cleaning service")
                            .foregroundColor(.green)
                    }
                    .buttonStyle(PlainButtonStyle())
                    Text("or 2 separate sessions.")
                }
                .font(.footnote)
                .padding(.horizontal)
                .fixedSize(horizontal: false, vertical: true)
                
                // Premium Service
                Text("Choose Premium Service")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                    .padding(.top)
                
                Button(action: {
                    isPremiumSelected.toggle()
                }) {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.orange)
                            .padding(8)
                            .background(Color.orange.opacity(0.2))
                            .clipShape(Circle())
                        
                        Text("Premium Service")
                            .fontWeight(.medium)
                        
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        // Toggle switch
                        ZStack {
                            Capsule()
                                .fill(isPremiumSelected ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 50, height: 30)
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 26, height: 26)
                                .offset(x: isPremiumSelected ? 10 : -10)
                        }
                        .animation(.spring(), value: isPremiumSelected)
                    }
                    .padding()
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(10)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // Standard cleaning supplies
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    
                    Text("The service includes standard cleaning supplies")
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .foregroundColor(.gray)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                .padding(.horizontal)
                
                // Add-on service
                Text("Add-on service")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                    .padding(.top)
                
                Text("You can choose to add services.")
                    .foregroundColor(.gray)
                    .padding(.horizontal)
                
                // Add-on services grid
                HStack(spacing: 15) {
                    // Cooking add-on
                    VStack {
                        ZStack {
                            Rectangle()
                                .fill(Color.white)
                                .frame(width: 170, height: 170)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                            
                            VStack {
                                Image(systemName: "frying.pan")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray)
                                    .padding(.bottom, 10)
                                
                                Text("Cooking")
                                    .fontWeight(.medium)
                                
                                Text("+1h")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    
                    // Ironing add-on
                    VStack {
                        ZStack {
                            Rectangle()
                                .fill(Color.white)
                                .frame(width: 170, height: 170)
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                            
                            VStack {
                                Image(systemName: "tshirt")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray)
                                    .padding(.bottom, 10)
                                
                                Text("Ironing")
                                    .fontWeight(.medium)
                                
                                Text("+1h")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                // Options
                Text("Options")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                    .padding(.top)
                
                // House with pets
                Button(action: {
                    hasHousePets.toggle()
                }) {
                    HStack {
                        Image(systemName: "pawprint.fill")
                            .foregroundColor(.orange)
                        
                        Text("House with pets")
                            .fontWeight(.medium)
                        
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        // Toggle switch
                        ZStack {
                            Capsule()
                                .fill(hasHousePets ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 50, height: 30)
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 26, height: 26)
                                .offset(x: hasHousePets ? 10 : -10)
                        }
                        .animation(.spring(), value: hasHousePets)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // Manually choose Tasker
                Button(action: {
                    manuallyChooseTasker.toggle()
                }) {
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(.orange)
                        
                        Text("Manually choose Tasker")
                            .fontWeight(.medium)
                        
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        // Toggle switch
                        ZStack {
                            Capsule()
                                .fill(manuallyChooseTasker ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 50, height: 30)
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 26, height: 26)
                                .offset(x: manuallyChooseTasker ? 10 : -10)
                        }
                        .animation(.spring(), value: manuallyChooseTasker)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // Prioritize favorite Taskers
                Button(action: {
                    prioritizeFavoriteTasks.toggle()
                }) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.orange)
                        
                        Text("Prioritize favorite Taskers")
                            .fontWeight(.medium)
                        
                        Image(systemName: "questionmark.circle")
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        // Toggle switch
                        ZStack {
                            Capsule()
                                .fill(prioritizeFavoriteTasks ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 50, height: 30)
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 26, height: 26)
                                .offset(x: prioritizeFavoriteTasks ? 10 : -10)
                        }
                        .animation(.spring(), value: prioritizeFavoriteTasks)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                Spacer(minLength: 100)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Image(systemName: "info.circle")
            }
        }
        .overlay(
            VStack {
                Spacer()
                HStack {
                    Text("270,000 VND/3h")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text("Next")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                .padding()
                .background(Color.green)
                .cornerRadius(10)
                .padding(.horizontal)
            }
        )
    }
}

#Preview {
    OnDemandCleaningView()
}

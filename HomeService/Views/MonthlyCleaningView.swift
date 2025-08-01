import SwiftUI

struct MonthlyCleaningView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject var model = CleaningServiceModel()
    @State private var isNextScreenPresented = false
    
    // Add StateObject to observe address changes
    @StateObject private var addressManager = AddressManager.shared
    
    // Add state for address list sheet
    @State private var isShowingAddressList = false
    
    // Add state to store selected address
    @State private var selectedAddress: Address?
    	
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Updated Location Section to display selected address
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
                
                // Duration Section
                Text("Duration")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                Text("Please estimate the exact area for cleaning")
                    .foregroundColor(.gray)
                    .padding(.horizontal)
                
                // 2 hours option
                Button(action: {
                    model.selectedDuration = "2 hours"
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
                    .background(model.selectedDuration == "2 hours" ? Color.orange.opacity(0.1) : Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(model.selectedDuration == "2 hours" ? Color.orange : Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // 3 hours option
                Button(action: {
                    model.selectedDuration = "3 hours"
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
                    .background(model.selectedDuration == "3 hours" ? Color.orange.opacity(0.1) : Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(model.selectedDuration == "3 hours" ? Color.orange : Color.gray.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // 4 hours option
                Button(action: {
                    model.selectedDuration = "4 hours"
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
                    .background(model.selectedDuration == "4 hours" ? Color.orange.opacity(0.1) : Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(model.selectedDuration == "4 hours" ? Color.orange : Color.gray.opacity(0.3), lineWidth: 1)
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
                
                // Options
                Text("Options")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                    .padding(.top)
                
                // House with pets
                Button(action: {
                    model.hasHousePets.toggle()
                }) {
                    HStack {
                        Image(systemName: "pawprint.fill")
                            .foregroundColor(.orange)
                        
                        Text("House with pets")
                            .fontWeight(.medium)
                        
                        Spacer()
                        
                        // Toggle switch
                        ZStack {
                            Capsule()
                                .fill(model.hasHousePets ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 50, height: 30)
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 26, height: 26)
                                .offset(x: model.hasHousePets ? 10 : -10)
                        }
                        .animation(.spring(), value: model.hasHousePets)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // Manually choose Tasker
                Button(action: {
                    model.manuallyChooseTasker.toggle()
                }) {
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(.orange)
                        
                        Text("Manually choose Tasker")
                            .fontWeight(.medium)
                        
                        Spacer()
                        
                        // Toggle switch
                        ZStack {
                            Capsule()
                                .fill(model.manuallyChooseTasker ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 50, height: 30)
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 26, height: 26)
                                .offset(x: model.manuallyChooseTasker ? 10 : -10)
                        }
                        .animation(.spring(), value: model.manuallyChooseTasker)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)
                
                // Prioritize favorite Taskers
                Button(action: {
                    model.prioritizeFavoriteTasks.toggle()
                }) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.orange)
                        
                        Text("Prioritize favorite Taskers")
                            .fontWeight(.medium)
                        
                        Spacer()
                        
                        // Toggle switch
                        ZStack {
                            Capsule()
                                .fill(model.prioritizeFavoriteTasks ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 50, height: 30)
                            
                            Circle()
                                .fill(Color.white)
                                .frame(width: 26, height: 26)
                                .offset(x: model.prioritizeFavoriteTasks ? 10 : -10)
                        }
                        .animation(.spring(), value: model.prioritizeFavoriteTasks)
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
        .overlay(
            VStack {
                Spacer()
                Button(action: {
                    isNextScreenPresented = true
                }) {
                    HStack {
                        Text("\(model.totalPrice)/\(model.selectedDuration)")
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
            }
        )
        .sheet(isPresented: $isShowingAddressList) {
            AddressSelectionView(selectedAddress: $selectedAddress, isPresented: $isShowingAddressList)
        }
        .fullScreenCover(isPresented: $isNextScreenPresented) {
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

// Create a new view for address selection
struct AddressSelectionView: View {
    @Binding var selectedAddress: Address?
    @Binding var isPresented: Bool
    @StateObject private var addressManager = AddressManager.shared
    @State private var showingAddAddress = false
    
    var body: some View {
        NavigationView {
            List {
                if addressManager.addresses.isEmpty {
                    Text("You do not have any address yet")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    ForEach(addressManager.addresses) { address in
                        Button(action: {
                            selectedAddress = address
                            isPresented = false
                        }) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(address.street)
                                        .font(.headline)
                                    
                                    if address.isDefault {
                                        Text("Default")
                                            .font(.caption)
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(Color.blue)
                                            .cornerRadius(4)
                                    }
                                    
                                    Spacer()
                                    
                                    if selectedAddress?.id == address.id {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(.blue)
                                    }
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
                }
            }
            .navigationTitle("Select Address")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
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
        }
    }
}


#Preview {
    MonthlyCleaningView()
}

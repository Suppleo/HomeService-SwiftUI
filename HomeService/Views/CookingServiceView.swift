import SwiftUI

struct CookingServiceView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = CookingServiceModel()
    @State private var showWorkingTimeView = false
    @StateObject private var addressManager = AddressManager.shared
    @State private var isShowingAddressList = false
    @State private var selectedAddress: Address?
    
    var body: some View {
        VStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Updated Location header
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
                    
                    // People
                    Text("People")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    PeopleCounterView(count: $viewModel.numberOfPeople)
                    
                    // Courses
                    Text("Courses")
                        .font(.headline)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    VStack(spacing: 15) {
                        // 2 courses option
                        CourseOptionView(
                            title: "2 courses",
                            selectedCourses: $viewModel.selectedCourses,
                            courseInputs: $viewModel.twoCourseInputs
                        )
                        
                        // 3 courses option
                        CourseOptionView(
                            title: "3 courses",
                            selectedCourses: $viewModel.selectedCourses,
                            courseInputs: $viewModel.threeCourseInputs
                        )
                        
                        // 4 courses option
                        CourseOptionView(
                            title: "4 courses",
                            selectedCourses: $viewModel.selectedCourses,
                            courseInputs: $viewModel.fourCourseInputs
                        )
                    }
                    .padding(.horizontal)
                    
                    // Prefer style
                    Text("Prefer style")
                        .font(.headline)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    VStack(spacing: 15) {
                        StyleOptionView(title: "Northern", preferStyle: $viewModel.preferStyle)
                        StyleOptionView(title: "Central", preferStyle: $viewModel.preferStyle)
                        StyleOptionView(title: "Southern", preferStyle: $viewModel.preferStyle)
                    }
                    .padding(.horizontal)
                    
                    // Dessert
                    Text("Dessert")
                        .font(.headline)
                        .padding(.horizontal)
                        .padding(.top)
                    
                    Toggle(isOn: $viewModel.includeFruit) {
                        Text("Fruit")
                            .fontWeight(.semibold)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .toggleStyle(SwitchToggleStyle(tint: .green))
                    
                    // Note to customers
                    Text("Note")
                        .font(.headline)
                        .padding(.horizontal)
                        .padding(.top)
                                       
                    Text("Customers should prepare their own cooking ingredients")
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    
                    Spacer(minLength: 80)
                }
            }
            
            // Footer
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
                        Text(viewModel.totalPrice)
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
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .sheet(isPresented: $isShowingAddressList) {
            AddressSelectionView(selectedAddress: $selectedAddress, isPresented: $isShowingAddressList)
        }
        .fullScreenCover(isPresented: $showWorkingTimeView) {
            WorkingTimeView(model: viewModel)
                .onAppear {
                    if let selectedAddress = selectedAddress {
                        viewModel.selectedAddress = selectedAddress
                    }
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

// People Counter View
struct PeopleCounterView: View {
    @Binding var count: Int
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                CounterButton(systemImage: "minus", action: {
                    if count > 1 {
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
        .padding(.horizontal)
    }
}

// Course Option View
struct CourseOptionView: View {
    let title: String
    @Binding var selectedCourses: String
    @Binding var courseInputs: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title)
                    .fontWeight(.semibold)
                Spacer()
                
                if selectedCourses == title {
                    Image(systemName: "checkmark")
                        .foregroundColor(.orange)
                }
            }
            
            // Course input fields
            if selectedCourses == title {
                ForEach(0..<courseInputs.count, id: \.self) { index in
                    TextField("Enter Course \(index + 1)", text: $courseInputs[index])
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.vertical, 5)
                }
            }
        }
        .padding()
        .background(selectedCourses == title ? Color.white : Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(selectedCourses == title ? Color.orange : Color.clear, lineWidth: 1)
        )
        .onTapGesture {
            selectedCourses = title
        }
    }
}

// Style Option View
struct StyleOptionView: View {
    let title: String
    @Binding var preferStyle: String
    
    var body: some View {
        HStack {
            Text(title)
                .fontWeight(.semibold)
            Spacer()
            
            if preferStyle == title {
                Image(systemName: "checkmark")
                    .foregroundColor(.orange)
            }
        }
        .padding()
        .background(preferStyle == title ? Color.white : Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(preferStyle == title ? Color.orange : Color.clear, lineWidth: 1)
        )
        .onTapGesture {
            preferStyle = title
        }
    }
}

// Helper components
struct CounterButton: View {
    let systemImage: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.orange)
        }
    }
}

// Preview
struct CookingServiceView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            CookingServiceView()
        }
    }
}


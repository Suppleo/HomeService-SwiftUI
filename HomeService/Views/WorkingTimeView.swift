import SwiftUI

struct WorkingTimeView<T: ObservableObject>: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var model: T
    @State private var showConfirmAndPay = false
    @FocusState private var isNoteFocused: Bool
    
    @State private var selectedHour: Int = 0
    @State private var selectedMinute: Int = 0
    @State private var selectedAmPm: String = "AM"
    
    private var isCleaningModel: Bool {
        return model is CleaningServiceModel
    }
    
    private var isChildCareModel: Bool {
        return model is ChildCareModel
    }
    
    private var isCookingModel: Bool {
        return model is CookingServiceModel
    }
    
    private func getBindingForDate() -> Binding<Date> {
        if let cleaningModel = model as? CleaningServiceModel {
            return Binding(
                get: { cleaningModel.selectedDate },
                set: { cleaningModel.selectedDate = $0 }
            )
        } else if let childCareModel = model as? ChildCareModel {
            return Binding(
                get: { childCareModel.selectedDate },
                set: { childCareModel.selectedDate = $0 }
            )
        } else if let cookingModel = model as? CookingServiceModel {
            return Binding(
                get: { cookingModel.selectedDate },
                set: { cookingModel.selectedDate = $0 }
            )
        }
        return .constant(Date())
    }
    
    private func getBindingForTime() -> Binding<Date> {
        if let cleaningModel = model as? CleaningServiceModel {
            return Binding(
                get: { cleaningModel.selectedTime },
                set: { cleaningModel.selectedTime = $0 }
            )
        } else if let childCareModel = model as? ChildCareModel {
            return Binding(
                get: { childCareModel.selectedTime },
                set: { childCareModel.selectedTime = $0 }
            )
        } else if let cookingModel = model as? CookingServiceModel {
            return Binding(
                get: { cookingModel.selectedTime },
                set: { cookingModel.selectedTime = $0 }
            )
        }
        return .constant(Date())
    }
    
    private func getBindingForWeeklySchedule() -> Binding<Bool> {
        if let cleaningModel = model as? CleaningServiceModel {
            return Binding(
                get: { cleaningModel.isWeeklyScheduleEnabled },
                set: { cleaningModel.isWeeklyScheduleEnabled = $0 }
            )
        } else if let childCareModel = model as? ChildCareModel {
            return Binding(
                get: { childCareModel.isWeeklyScheduleEnabled },
                set: { childCareModel.isWeeklyScheduleEnabled = $0 }
            )
        } else if let cookingModel = model as? CookingServiceModel {
            return Binding(
                get: { cookingModel.isWeeklyScheduleEnabled },
                set: { cookingModel.isWeeklyScheduleEnabled = $0 }
            )
        }
        return .constant(false)
    }
    
    private func getBindingForNoteText() -> Binding<String> {
        if let cleaningModel = model as? CleaningServiceModel {
            return Binding(
                get: { cleaningModel.noteText },
                set: { cleaningModel.noteText = $0 }
            )
        } else if let childCareModel = model as? ChildCareModel {
            return Binding(
                get: { childCareModel.noteText },
                set: { childCareModel.noteText = $0 }
            )
        } else if let cookingModel = model as? CookingServiceModel {
            return Binding(
                get: { cookingModel.noteText },
                set: { cookingModel.noteText = $0 }
            )
        }
        return .constant("")
    }
    
    private var totalPrice: String {
        if let cleaningModel = model as? CleaningServiceModel {
            return cleaningModel.totalPrice
        } else if let childCareModel = model as? ChildCareModel {
            return childCareModel.totalPrice
        } else if let cookingModel = model as? CookingServiceModel {
            return cookingModel.totalPrice
        }
        return "0 VND"
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Back button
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
                
                Text("Choose working time")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                Spacer()
                
                // Date selection
                VStack(alignment: .leading) {
                    Text("Date")
                        .fontWeight(.medium)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(getDatesInCurrentWeek(), id: \.self) { date in
                                Button(action: {
                                    getBindingForDate().wrappedValue = date
                                }) {
                                    VStack {
                                        Text(getWeekdayShort(from: date))
                                        Text(getDayOfMonth(from: date))
                                    }
                                    .padding(10)
                                    .background(isSameDay(date1: getBindingForDate().wrappedValue, date2: date) ? Color.orange : Color.white)
                                    .foregroundColor(isSameDay(date1: getBindingForDate().wrappedValue, date2: date) ? .white : .black)
                                    .cornerRadius(10)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                // Time selection
                VStack(alignment: .leading) {
                    Text("Time")
                        .fontWeight(.medium)
                    
                    HStack {
                        Picker("Hour", selection: $selectedHour) {
                            ForEach(1..<13) { hour in
                                Text(String(format: "%d", hour)).tag(hour)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        
                        Text(":")
                        
                        Picker("Minute", selection: $selectedMinute) {
                            ForEach([0, 15, 30, 45], id: \.self) { minute in
                                Text(String(format: "%02d", minute)).tag(minute)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        
                        Picker("AM/PM", selection: $selectedAmPm) {
                            Text("AM").tag("AM")
                            Text("PM").tag("PM")
                        }
                        .pickerStyle(WheelPickerStyle())
                    }
                }
                .padding(.horizontal)
                .onChange(of: selectedHour) { _ in updateTime() }
                .onChange(of: selectedMinute) { _ in updateTime() }
                .onChange(of: selectedAmPm) { _ in updateTime() }
                
                // Weekly schedule toggle
                HStack {
                    Text("Weekly Schedule")
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    Toggle("", isOn: getBindingForWeeklySchedule())
                        .labelsHidden()
                }
                .padding(.horizontal)
                
                // Notes section
                VStack(alignment: .leading) {
                    Text("Notes for Tasker")
                        .fontWeight(.medium)
                    
                    Text("This note will help Tasker do a better job")
                        .foregroundColor(.gray)
                    
                    TextEditor(text: getBindingForNoteText())
                        .frame(height: 100)
                        .focused($isNoteFocused)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .overlay(
                            Text("If you have any further requests, please enter them here")
                                .foregroundColor(.gray.opacity(0.5))
                                .padding(8)
                                .allowsHitTesting(false)
                                .opacity(getBindingForNoteText().wrappedValue.isEmpty ? 1 : 0)
                        )
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Next button
                Button(action: {
                    showConfirmAndPay = true
                }) {
                    HStack {
                        Text(totalPrice)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Text("Next")
                            .fontWeight(.bold)
                    }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .padding(.horizontal)
                }
            }
            .onAppear(perform: initializeTimeComponents)
            .contentShape(Rectangle())
            .onTapGesture {
                isNoteFocused = false
            }
        }
        .fullScreenCover(isPresented: $showConfirmAndPay) {
            ConfirmAndPayView(viewModel: model)
        }
    }
    
    private func initializeTimeComponents() {
        let calendar = Calendar.current
        let time = getBindingForTime().wrappedValue
        let components = calendar.dateComponents([.hour, .minute], from: time)
        
        selectedHour = components.hour ?? 0
        selectedMinute = components.minute ?? 0
        selectedAmPm = (selectedHour >= 12) ? "PM" : "AM"
        if selectedHour > 12 { selectedHour -= 12 }
        if selectedHour == 0 { selectedHour = 12 }
    }
    
    private func updateTime() {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: getBindingForDate().wrappedValue)
        
        var hour = selectedHour
        if selectedAmPm == "PM" && hour < 12 { hour += 12 }
        if selectedAmPm == "AM" && hour == 12 { hour = 0 }
        
        components.hour = hour
        components.minute = selectedMinute
        
        if let newDate = calendar.date(from: components) {
            getBindingForTime().wrappedValue = newDate
        }
    }
    
    func getDatesInCurrentWeek() -> [Date] {
        let calendar = Calendar.current
        let today = Date()
        var dates: [Date] = []
        
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: today) {
                dates.append(date)
            }
        }
        
        return dates
    }
    
    func getWeekdayShort(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEE"
        return dateFormatter.string(from: date)
    }
    
    func getDayOfMonth(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "d"
        return dateFormatter.string(from: date)
    }
    
    func isSameDay(date1: Date, date2: Date) -> Bool {
        let calendar = Calendar.current
        return calendar.isDate(date1, inSameDayAs: date2)
    }
}

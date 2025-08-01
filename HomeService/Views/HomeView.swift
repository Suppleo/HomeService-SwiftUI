//
//  HomeView.swift
//  HomeService
//
//  Created by umtlab03im03 on 18/3/25.

import SwiftUI

struct HomeView: View {
    @State private var currentTab = 0
    @State private var showUnsupportedAlert = false
    @State private var navigateToCookingService = false
    @State private var fullName: String = "guest".localized
    @ObservedObject private var languageManager = LanguageManager.shared
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.orange.opacity(0.2).edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Head
                        HStack{
                            Text("\("hi".localized) \(fullName)")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                            Spacer()
                            
                            // Thay thế Button hiện tại bằng LanguageToggleButton đã được định nghĩa
                            LanguageToggleButton()
                        }
                        .padding(.horizontal)
                        .padding(.top, 10)
                        
                        // Info Card
                        VStack(spacing: 15) {
                            Text("service_info".localized)
                                .font(.headline)
                                .foregroundColor(.orange)
                                .padding(.horizontal)
                                .padding(.top, 10)
                            
                            HStack {
                                // Left section
                                HStack {
                                    Image(systemName: "bitcoinsign.circle.fill")
                                        .foregroundColor(.orange)
                                        .font(.title2)
                                    
                                    Text("0 đ")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.1))
                                
                                // Divider
                                Rectangle()
                                    .frame(width: 1, height: 40)
                                    .foregroundColor(.gray.opacity(0.3))
                                
                                // Right section
                                HStack {
                                    Image(systemName: "star.circle.fill")
                                        .foregroundColor(.orange)
                                        .font(.title2)
                                    
                                    Text("0 \("points".localized)")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.1))
                            }
                        }
                        .background(Color.white)
                        .cornerRadius(15)
                        .padding(.horizontal)
                        
                        let banners = ["banner8", "banner9", "banner10", "banner11", "banner12"]

                        VStack {
                                    TabView(selection: $currentTab) {
                                        ForEach(Array(banners.enumerated()), id: \.element) { index, bannerName in
                                            Image(bannerName)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(maxWidth: .infinity, minHeight: 180)
                                                .clipShape(RoundedRectangle(cornerRadius: 15))
                                                .tag(index) // Gán tag là index
                                        }
                                    }
                                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
                                    .frame(height: 200)
                                    .padding(.horizontal)
                                    .onReceive(Timer.publish(every: 3, on: .main, in: .common).autoconnect()) { _ in
                                        withAnimation {
                                            currentTab = (currentTab + 1) % banners.count // Tự động chuyển tab
                                        }
                                    }
                                }
                        
                        // Services Section
                        HStack {
                            Text("service".localized)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                        
                        // Services Grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ServiceButton(iconName: "leaf", title: "cleaning".localized, subtitle: "", badge: "", showNewBadge: false, isCookingService: false, showUnsupportedAlert: $showUnsupportedAlert, navigateToCookingService: $navigateToCookingService)
                            
                            ServiceButton(iconName: "figure.child", title: "child_care".localized, subtitle: "", badge: "", showNewBadge: false, isCookingService: false, showUnsupportedAlert: $showUnsupportedAlert, navigateToCookingService: $navigateToCookingService)
                            
                            NavigationLink(destination: CookingServiceView()) {
                                ServiceItem(
                                    iconName: "cooktop.fill",
                                    title: "home_cooking".localized,
                                    subtitle: "",
                                    badge: "",
                                    showNewBadge: false
                                )
                            }
                        }
                        .padding(.horizontal)
                        
                        // Phần Rewards
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("rewards".localized)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                
                                Spacer()
                                
                                Text("more".localized)
                                    .foregroundColor(.green)
                            }
                            .padding(.horizontal)
                            
                            // Vouchers có thể cuộn ngang
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 15) {
                                    // Voucher thứ nhất
                                    VoucherCard(
                                        title: "voucher".localized + " 12% " + "for bills from 300,000 VND on Fahasa.com",
                                        provider: "Fahasa.com",
                                        points: "50",
                                        hasSpidermanItems: false
                                    )
                                    
                                    // Voucher thứ hai
                                    VoucherCard(
                                        title: "voucher".localized + " 30% " + "watch video on youtube".localized,
                                        provider: "Viettel Store",
                                        points: "50",
                                        hasSpidermanItems: false
                                    )
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top)
                        
                        Spacer().frame(height: 90)
                    }
                }
            }
            .navigationBarHidden(true)
            .alert(isPresented: $showUnsupportedAlert) {
                Alert(
                    title: Text("unsupported_alert_title".localized),
                    message: Text("unsupported_alert_message".localized),
                    dismissButton: .default(Text("close".localized))
                )
            }
            .onAppear {
                if let savedFullName = SessionManager.shared.fullName {
                    fullName = savedFullName
                }
            }
        }
    }
}

struct ServiceButton: View {
    var iconName: String
    var title: String
    var subtitle: String
    var badge: String
    var showNewBadge: Bool
    var isCookingService: Bool
    @Binding var showUnsupportedAlert: Bool
    @Binding var navigateToCookingService: Bool
    @State private var showMonthlyCleaningFullScreen = false
    @State private var navigateToChildCareView = false
    
    var body: some View {
        if isCookingService {
            NavigationLink(destination: CookingServiceView()) {
                ServiceItem(
                    iconName: iconName,
                    title: title,
                    subtitle: subtitle,
                    badge: badge,
                    showNewBadge: showNewBadge
                )
            }
        } else {
            Button(action: {
                if title == "cleaning".localized && subtitle == "" {
                    showMonthlyCleaningFullScreen = true
                } else if title == "child_care".localized {
                    navigateToChildCareView = true
                } else {
                    showUnsupportedAlert = true
                }
            }) {
                ServiceItem(
                    iconName: iconName,
                    title: title,
                    subtitle: subtitle,
                    badge: badge,
                    showNewBadge: showNewBadge
                )
            }
            .fullScreenCover(isPresented: $showMonthlyCleaningFullScreen) {
                MonthlyCleaningView()
            }
            .background(
                NavigationLink(
                    destination: ChildCareView(),
                    isActive: $navigateToChildCareView,
                    label: { EmptyView() }
                )
            )
        }
    }
}

struct ZalopayPromoView: View {
    @ObservedObject private var languageManager = LanguageManager.shared
    
    var body: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                gradient: Gradient(colors: [Color.orange.opacity(0.1), Color.pink.opacity(0.2)]),
                startPoint: .leading,
                endPoint: .trailing
            )
            
            HStack {
                VStack(alignment: .leading, spacing: 10) {
                    // Zalopay logo
                    HStack {
                        Text("house".localized)
                            .fontWeight(.bold)
                        Text("|")
                        Text("Zalopay")
                            .fontWeight(.bold)
                    }
                    .font(.caption)
                    .padding(5)
                    .background(Color.white)
                    .cornerRadius(5)
                    
                    Spacer()
                    
                    // Voucher
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.green)
                            .frame(width: 120, height: 40)
                        
                        Text("20,000VND")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                }
                .padding()
                
                Spacer()
                
                VStack(alignment: .leading, spacing: 5) {
                    // Promo Text
                    Text("march_is_gentle".localized)
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Text("light_wallet_clean_house".localized)
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    HStack {
                        Text("with".localized)
                            .foregroundColor(.red)
                            .italic()
                        Text("Zalopay")
                            .foregroundColor(.blue)
                            .fontWeight(.bold)
                    }
                    
                    // Promo Code Button
                    HStack {
                        Text("enter_code".localized)
                            .font(.caption)
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .background(Color(UIColor.darkGreen))
                            .foregroundColor(.white)
                        
                        Text("DONNHA")
                            .font(.caption)
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .background(Color.orange)
                            .foregroundColor(.white)
                    }
                    .cornerRadius(5)
                    
                    Spacer()
                }
                .padding()
                .frame(width: 200)
            }
            
            // 20% Badge Top Right
            VStack {
                ZStack {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 50, height: 50)
                    
                    Text("20%\n\("off".localized)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                }
                .offset(x: -7, y: 5)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.top, 10)
        .frame(height: 180)
        .cornerRadius(15)
    }
}

struct ServiceItem: View {
    var iconName: String
    var title: String
    var subtitle: String
    var badge: String = ""
    var showNewBadge: Bool = false
    
    var body: some View {
        VStack {
            ZStack {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.orange.opacity(0.1))
                    .frame(height: 80)
                
                if !badge.isEmpty {
                    Text(badge)
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(4)
                        .background(Color.orange)
                        .cornerRadius(5)
                        .offset(x: 20, y: -20)
                }
                
                if showNewBadge {
                    Text("NEW")
                        .font(.caption2)
                        .foregroundColor(.white)
                        .padding(4)
                        .background(Color.red)
                        .cornerRadius(10)
                        .offset(x: 20, y: -20)
                }
                
                Image(systemName: iconName)
                    .font(.title)
                    .foregroundColor(.orange)
            }
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
            
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.orange)
            }
        }
    }
}

struct VoucherCard: View {
    var title: String
    var provider: String
    var points: String
    var hasSpidermanItems: Bool
    @ObservedObject private var languageManager = LanguageManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Hình ảnh Voucher
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [Color.red.opacity(0.8), Color.red.opacity(0.8), Color.orange.opacity(0.9)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                    .frame(height: 200)
                    .cornerRadius(15)
                
                VStack(alignment: .leading) {
                    // Logo nhà cung cấp (placeholder)
                    HStack {
                        Text(hasSpidermanItems ? "Fahasa.com" : "Viettel Store")
                            .font(.caption)
                            .padding(5)
                            .background(Color.white.opacity(0.7))
                            .cornerRadius(5)
                    }
                    
                    Spacer()
                    
                    if hasSpidermanItems {
                        // Nội dung Voucher 12%
                        Text("voucher".localized)
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("12%")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("maximum".localized)
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(5)
                            .background(Color.white.opacity(0.3))
                            .cornerRadius(5)
                    } else {
                        // Nội dung Voucher Watch
                        Text("voucher".localized)
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        
                        Text("watch".localized)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                }
                .padding()
            }
            
            // Chi tiết Voucher
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(2)
                
                Text(provider)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                HStack {
                    Image(systemName: "star.circle.fill")
                        .foregroundColor(.orange)
                    
                    Text(points)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                }
            }
            .padding(.horizontal, 5)
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
        .frame(width: 240)
    }
}


// Định nghĩa một extension cho Color để có darkGreen
extension UIColor {
    static let darkGreen = UIColor(red: 0, green: 0.5, blue: 0, alpha: 1.0)
}

// Thêm nút chuyển đổi ngôn ngữ
struct LanguageToggleButton: View {
    @ObservedObject var languageManager = LanguageManager.shared
    @State private var showLanguageSelection = false
    
    var body: some View {
        Button(action: {
            showLanguageSelection = true
        }) {
            HStack {
                // Thay đổi hình cờ thành hình tròn
                Image(languageManager.currentLanguage.flagIcon)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 25, height: 25) // Kích thước vuông
                    .clipShape(Circle()) // Cắt thành hình tròn
                
                Image(systemName: "chevron.down")
                    .foregroundColor(.black)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color.white.opacity(0.8))
            .cornerRadius(20)
        }
        .sheet(isPresented: $showLanguageSelection) {
            LanguageSelectionView()
        }
    }
}
#Preview {
    HomeView()
}

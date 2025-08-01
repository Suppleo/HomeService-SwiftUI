import SwiftUI

struct AccountView: View {
    @State private var showingEditProfile = false
    @State private var showingSettings = false
    @State private var profileImage: UIImage?
    @State private var isLoggedOut = false
    @State private var fullName: String = "guest".localized
    @ObservedObject private var languageManager = LanguageManager.shared
    
    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                HStack {
                    // Profile image with badge
                    ZStack(alignment: .bottomTrailing) {
                        if let image = profileImage {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 80, height: 80)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 80, height: 80)
                                .clipShape(Circle())
                        }
                        Image(systemName: "crown.fill")
                            .foregroundColor(.white)
                            .padding(6)
                            .background(Color.orange)
                            .clipShape(Circle())
                            .offset(x: 5, y: 5)
                    }
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("\(fullName)")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Button(action: {
                            showingEditProfile = true
                        }) {
                            HStack {
                                Text("edit_profile".localized)
                                    .foregroundColor(.green)
                                    .font(.subheadline)
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.green)
                                    .font(.caption)
                            }
                        }
                    }
                    .padding(.leading, 8)
                    
                    Spacer()
                }
                .padding()
            }
            .background(Color.white)
            
            Divider()
                .background(Color.gray.opacity(0.2))
                .padding(.vertical, 2)
            
            // Menu items
            Group {
                // bPay
                MenuItemRow(icon: "creditcard.fill", title: "pay".localized)
                
                Divider()
                    .padding(.leading, 65)
                
                // My Rewards
                MenuItemRow(icon: "gift.fill", title: "my_rewards".localized, badge: "2")
                
                Divider()
                    .padding(.leading, 65)
                
                // bRewards
                MenuItemRow(icon: "medal.fill", title: "rewards".localized)
            }
            
            Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(height: 15)
            
            Group {
                // Get Referral Gifts
                MenuItemRow(icon: "arrow.turn.up.right", title: "get_referral_gifts".localized)
                
                Divider()
                    .padding(.leading, 65)
                
                // Help
                MenuItemRow(icon: "questionmark.circle.fill", title: "help".localized)
            }
            
            Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(height: 15)
            
            // Settings with navigation
            MenuItemRow(icon: "gearshape.fill", title: "settings".localized) {
                showingSettings = true
            }
            
            Spacer()
            
            Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(height: 15)
            
            MenuItemRow(icon: "info.bubble.fill", title: "about_monkey5".localized) {
                if let url = URL(string: "https://saintsl4y3r.github.io/intro_monkey5/") {
                    UIApplication.shared.open(url)
                }
            }
            Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(height: 15)
            
            // Logout action
            MenuItemRow(icon: "rectangle.portrait.and.arrow.right", title: "log_out".localized) {
                isLoggedOut = true
            }
            .background(Color.white)
            .foregroundColor(.red)
            .tint(.red)
        }
        .onAppear {
            // Cập nhật fullName từ SessionManager khi màn hình xuất hiện
            if let savedFullName = SessionManager.shared.fullName {
                fullName = savedFullName
            }
        }
        .sheet(isPresented: $showingEditProfile) {
            // Khi sheet đóng lại, cập nhật lại fullName từ SessionManager
            if let savedFullName = SessionManager.shared.fullName {
                fullName = savedFullName
            }
        } content: {
            // Truyền binding profileImage để đồng bộ giữa hai view
            EditProfileView(profileImage: $profileImage)
        }
        .fullScreenCover(isPresented: $showingSettings) {
            SettingsView()
        }
        .fullScreenCover(isPresented: $isLoggedOut) {
            Login()
        }
    }
}

struct MenuItemRow: View {
    var icon: String
    var title: String
    var badge: String = ""
    var onTap: (() -> Void)?
    
    var body: some View {
        Button(action: {
            onTap?() // Call action when pressed
        }) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.gray)
                    .frame(width: 30, height: 30)
                    .padding(.leading)
                
                Text(title)
                    .font(.title3)
                    .padding(.leading, 20)
                
                Spacer()
                
                if !badge.isEmpty {
                    Text(badge)
                        .foregroundColor(.black)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.2))
                        .clipShape(Capsule())
                }
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
                    .padding(.trailing)
            }
            .padding(.vertical, 12)
            .background(Color.white)
        }
    }
}

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var showLanguageSelection = false
    @ObservedObject private var languageManager = LanguageManager.shared
    @State private var isLoggedOut = false
    
    var body: some View {
        NavigationView {
            List {
                SettingsRow(
                    icon: "flag.fill",
                    title: "country_territory".localized,
                    rightText: languageManager.currentLanguage == .english ? "Vietnam" : "Việt Nam",
                    rightImage: Image("vietnam_flag.svg")
                )
                
                Button(action: {
                    showLanguageSelection = true
                }) {
                    SettingsRow(
                        icon: "globe",
                        title: "language".localized,
                        rightText: languageManager.currentLanguage.displayName,
                        rightImage: Image(languageManager.currentLanguage.flagIcon)
                    )
                }
                
                Button(action: {
                    isLoggedOut = true
                }) {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: 20))
                            .foregroundColor(.red)
                            .frame(width: 24, height: 24)
                        
                        Text("log_out".localized)
                            .foregroundColor(.red)
                            .font(.system(size: 18))
                            .padding(.leading, 15)
                        
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationBarTitle("settings".localized, displayMode: .inline)
            .navigationBarItems(leading: Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.black)
                    .font(.system(size: 18, weight: .semibold))
            })
            .sheet(isPresented: $showLanguageSelection) {
                LanguageSelectionView()
            }
        }
        .fullScreenCover(isPresented: $isLoggedOut) {
            Login()
        }
    }
}


struct SettingsRow: View {
    var icon: String
    var title: String
    var rightText: String
    var rightImage: Image?
    
    init(icon: String, title: String, rightText: String, rightImage: Image? = nil) {
        self.icon = icon
        self.title = title
        self.rightText = rightText
        self.rightImage = rightImage
    }
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.black)
                .frame(width: 24, height: 24)
            
            Text(title)
                .font(.system(size: 18))
                .padding(.leading, 15)
            
            Spacer()
            
            if let image = rightImage {
                image
                    .resizable()
                    .frame(width: 28, height: 20)
            }
            
            Text(rightText)
                .foregroundColor(.gray)
                .padding(.trailing, 4)
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.system(size: 14))
        }
        .padding(.vertical, 8)
    }
}

// Preview
struct Account_Previews: PreviewProvider {
    static var previews: some View {
        AccountView()
    }
}

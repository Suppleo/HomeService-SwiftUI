import UIKit
import MomoiOSSwiftSdk
import GoogleSignIn // Thêm import này nếu bạn dùng Google Sign-In

class AppDelegate: UIResponder, UIApplicationDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Thực hiện các thiết lập khi ứng dụng khởi động
        print("Ứng dụng đã khởi động!")
        
        // Initialize GoogleSignInManager if needed
        // Ví dụ: GIDSignIn.sharedInstance.clientID = "YOUR_CLIENT_ID"
        
        return true
    }
    
    // Hợp nhất các hàm open URL
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        // Xử lý URL cho MoMo Payment
        if url.scheme == "momopartner" {
            MoMoPayment.handleOpenUrl(url: url, sourceApp: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String ?? "")
            return true
        }
        
        // Xử lý URL cho Google Sign-In
        if GIDSignIn.sharedInstance.handle(url) {
            return true
        }
        
        return false
    }
    
    // Bỏ hàm cũ này vì đã được hợp nhất vào hàm trên
    /*
    func application(_ application: UIApplication, open url: URL, sourceApplication: String?, annotation: Any) -> Bool {
        MoMoPayment.handleOpenUrl(url: url, sourceApp: sourceApplication!)
        return true
    }
    */

    // Các phương thức delegate khác có thể thêm vào nếu cần.
}

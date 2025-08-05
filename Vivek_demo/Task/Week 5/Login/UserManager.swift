import Foundation
import FBSDKLoginKit
import GoogleSignIn

class UserManager {
    static let shared = UserManager()
    
    private init() {}
    
    var currentUserEmail: String?
    var currentUserName: String?
    
    var isUserLoggedIn: Bool {
        return AccessToken.current != nil && !(AccessToken.current?.isExpired ?? true) || GIDSignIn.sharedInstance.hasPreviousSignIn()
    }
    
    var isLoggedIn: Bool {
        return AccessToken.current != nil && !(AccessToken.current?.isExpired ?? true)
    }
    
    var googleLogin: Bool {
        return GIDSignIn.sharedInstance.hasPreviousSignIn()
    }
    
    func logout() {
        LoginManager().logOut()
        GIDSignIn.sharedInstance.signOut()
        currentUserEmail = nil
    }
    
    func fetchLoggedInUserEmail(completion: @escaping (String?) -> Void) {
        guard let token = AccessToken.current else {
            completion(nil)
            return
        }
        
        let request = GraphRequest(graphPath: "me",
                                   parameters: ["fields": "email,name"],
                                   tokenString: token.tokenString,
                                   version: nil,
                                   httpMethod: .get)
        
        request.start { [weak self] connection, result, error in
            guard let self = self else { return }
            
            guard let resultDict = result as? [String: Any],
                  let email = resultDict["email"] as? String else {
                print("Error getting user data: \(error?.localizedDescription ?? "Unknown error")")
                completion(nil)
                return
            }
            
            self.currentUserEmail = email
            print("Successfully stored email: \(self.currentUserEmail ?? "N/A")")
            completion(self.currentUserEmail)
        }
    }
    
    func fetchLoggedInUserName(completion: @escaping (String?) -> Void) {
        GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
            guard let self = self else {
                completion(nil)
                return
            }
            
            if let user = user, let name = user.profile?.name {
                self.currentUserName = name
                print("Successfully stored name: \(self.currentUserName ?? "N/A")")
                completion(self.currentUserName)
            } else {
                completion(nil)
            }
        }
    }
}

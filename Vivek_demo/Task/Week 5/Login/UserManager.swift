import Foundation
import FBSDKLoginKit
import GoogleSignIn

class UserManager {
    static let shared = UserManager()
    
    private init() {
        // ✅ Clear expired Facebook token at startup
        if let token = AccessToken.current, token.isExpired {
            print("Clearing expired Facebook token at startup...")
            AccessToken.current = nil
            Profile.current = nil
        }
    }
    
    var currentUserEmail: String?
    var currentUserName: String?
    
    var isUserLoggedIn: Bool {
        return (AccessToken.current != nil && !(AccessToken.current?.isExpired ?? true))
            || GIDSignIn.sharedInstance.hasPreviousSignIn()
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
        if let token = AccessToken.current, !token.isExpired {
            // Token is valid → fetch email
            self.requestFacebookEmail(token: token, completion: completion)
        } else {
            // Token expired or nil → re-login
            print("Facebook token missing or expired, logging in again...")
            
            LoginManager().logIn(permissions: ["public_profile", "email"], from: nil) { [weak self] result, error in
                guard let self = self else { return }
                if let error = error {
                    print("Login error: \(error.localizedDescription)")
                    completion(nil)
                    return
                }
                if let result = result, !result.isCancelled, let token = AccessToken.current {
                    self.requestFacebookEmail(token: token, completion: completion)
                } else {
                    completion(nil)
                }
            }
        }
    }

    private func requestFacebookEmail(token: AccessToken, completion: @escaping (String?) -> Void) {
        let request = GraphRequest(graphPath: "me",
                                   parameters: ["fields": "email,name"],
                                   tokenString: token.tokenString,
                                   version: nil,
                                   httpMethod: .get)
        
        request.start { [weak self] _, result, error in
            guard let self = self else { return }
            guard let resultDict = result as? [String: Any],
                  let email = resultDict["email"] as? String else {
                print("Error getting user data: \(error?.localizedDescription ?? "Unknown error")")
                completion(nil)
                return
            }
            self.currentUserEmail = email
            print("Successfully stored email: \(email)")
            completion(email)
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

//
//  FirebaseManager.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 14/08/25.
//

import Foundation
import FirebaseAuth

typealias Completion = ((Result<User? , Error>) -> Void)

class FirebaseManager{
    static let manager = FirebaseManager()
    
    private var auth = Auth.auth()
    
    func signUp(email:String,password:String,completion:@escaping Completion)
    {
        auth.createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            completion(.success(result?.user))
        }
    }
    
    func signIn(email:String,password:String,completion:@escaping Completion)
    {
        auth.signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            completion(.success(result?.user))
        }
    }
    
    func resetPassword(email: String, completion: @escaping Completion) {
        auth.sendPasswordReset(withEmail: email) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(nil)) // No user object returned
            }
        }
    }

}

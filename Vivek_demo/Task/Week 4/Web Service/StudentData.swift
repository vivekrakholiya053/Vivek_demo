//
//  StudentData.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 23/07/25.
//

import Foundation

struct StudentRecord : Decodable{
    let status : Bool
    let statusCode : Int
    let message : String
    let data : [StudentData]
}

struct StudentData : Decodable{
    
    var user_id : Int
    var name : String
    var email : String
    var profile_pic : String
    var created_at : String
}

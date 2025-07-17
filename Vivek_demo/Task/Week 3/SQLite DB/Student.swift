//
//  Student.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 15/07/25.
//

import UIKit

class Student1{
    var id:Int = 0
    var name:String = ""
    var email:String = ""
    var image:UIImage?
    
    init(id: Int, name: String, email: String, image: UIImage? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.image = image
    }
}

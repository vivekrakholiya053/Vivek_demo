//
//  DatabaseHelper.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit
import SQLite3

class DatabaseHelper{
    
    init()
    {
        openDatabase()
        createTable()
    }
    var db:OpaquePointer?
    
    func openDatabase()
    {
        let fileURL = try! FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("Registration.sqlite")
        
        if sqlite3_open(fileURL.path, &db) != SQLITE_OK{
            print("Error While opening database")
        }
        print(fileURL.path)
    }
    
    func createTable()
    {
        let createTable = "create table IF NOT EXISTS Student1(id INTEGER PRIMARY KEY AUTOINCREMENT ,name TEXT,email TEXT,image BLOB);"
        var stmt:OpaquePointer?
        
        if sqlite3_prepare(db, createTable, -1, &stmt, nil) != SQLITE_OK
        {
            print("Error while creating table")
        }
        
        if sqlite3_step(stmt) == SQLITE_DONE{
            print("Table Created Sucessfully...!")
        }
    }
    
    func Insert(name:String,email:String,image:UIImage?)
    {
        let insert = "Insert into Student1 (name,email,image) values (?,?,?)"
        var stmt : OpaquePointer?
        
        if sqlite3_prepare(db, insert, -1, &stmt, nil) != SQLITE_OK{
            print("Error while Inserting..!")
        }
            
        sqlite3_bind_text(stmt, 1, (name as NSString).utf8String, -1, nil)
        sqlite3_bind_text(stmt, 2, (email as NSString).utf8String, -1, nil)
        
        if let image = image , let imageData = image.jpegData(compressionQuality: 1.0)
        {
            sqlite3_bind_blob(stmt, 3, (imageData as NSData).bytes, Int32(imageData.count), nil)
        }
        
        
        if sqlite3_step(stmt) == SQLITE_DONE{
            print("Insert Sucessfully...!")
        }
    }
    
    func getData() -> [Student1]
    {
        let fetch = "select *from Student1"
        var stmt : OpaquePointer?
        var students : [Student1] = []
        
        if sqlite3_prepare(db, fetch, -1, &stmt, nil) != SQLITE_OK{
            print("Error while fetching..!")
        }
        
        while sqlite3_step(stmt) == SQLITE_ROW
        {
            let id = sqlite3_column_int(stmt, 0)
            var name = ""
            if let cName = sqlite3_column_text(stmt, 1) {
                name = String(cString: cName)
            }

            var email = ""
            if let cEmail = sqlite3_column_text(stmt, 2) {
                email = String(cString: cEmail)
            }
            
            var image : UIImage?
            if let imageDataPointer = sqlite3_column_blob(stmt, 3){
                let dataSize = sqlite3_column_bytes(stmt, 3)
                let data = Data(bytes: imageDataPointer, count: Int(dataSize))
                image = UIImage(data: data)
            }
            
            students.append(Student1(id: Int(id), name: name, email: email, image: image))
        }
        return students
    }
    
    func delete(id:Int)
    {
        let delete = "delete from Student1 where id = ?"
        var stmt : OpaquePointer?
        
        if sqlite3_prepare(db, delete, -1, &stmt, nil) != SQLITE_OK
        {
            print("Error while deleting...!")
        }
        
        sqlite3_bind_int(stmt, 1,Int32(id))
        
        if sqlite3_step(stmt) == SQLITE_DONE{
            print("sucessfully deleted data..!")
        }
    }
    
    func update(id:Int,name:String,email:String,image:UIImage?)
    {
        let update = "UPDATE Student1 SET name = ?, email = ?, image = ? WHERE id = ?"
        var stmt : OpaquePointer?
        
        if sqlite3_prepare(db, update, -1, &stmt, nil) != SQLITE_OK{
            print("Error while updating...!")
        }
        
        sqlite3_bind_text(stmt, 1, (name as NSString).utf8String, -1, nil)
        sqlite3_bind_text(stmt, 2, (email as NSString).utf8String, -1, nil)
        
        if let img = image, let imgData = img.jpegData(compressionQuality: 1.0) {
                sqlite3_bind_blob(stmt, 3, (imgData as NSData).bytes, Int32(imgData.count), nil)
        } else {
            sqlite3_bind_null(stmt, 3)
        }
        
        sqlite3_bind_int(stmt, 4, Int32(id))
        
        if sqlite3_step(stmt) == SQLITE_DONE{
            print("Data Updated...!")
        }
    }
}

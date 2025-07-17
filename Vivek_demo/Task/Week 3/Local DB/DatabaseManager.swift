//
//  DatabaseManager.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 16/07/25.
//

import Foundation
import UIKit
import CoreData

class DatabaseManager{
    
   
    let context = (UIApplication.shared.delegate as? AppDelegate)?.persistentContainer.viewContext
    
    
    func insert(obeject:[String:String])
    {
        let entity = NSEntityDescription.insertNewObject(forEntityName: "Student", into: context!) as! Student
        
        entity.name = (obeject["name"])
        entity.email = (obeject["email"])
        entity.contactNo = obeject["contactNo"]
        
        do{
            try context?.save()
            print("Student inserted successfully.")

        }
        catch{
            print("Error while Inserting")
        }
    }
    func getData() -> [Student]
    {
        let fetchRequest : NSFetchRequest<NSFetchRequestResult> = Student.fetchRequest()
        do{
            let fetch = try context?.fetch(fetchRequest) as! [Student]
            return fetch
        }
        catch{
            print("Error while fetching")
            return []
        }
    }
    func deleteData(id:Int) -> [Student]
    {
        var student = getData()
        context?.delete(student[id])
        student.remove(at: id)
        do{
            try context!.save()
            print("Deta deleted...!")
        }
        catch{
            print("Error while deleting...!")
        }
        return student
    }
    
    func updateDetail(student:Student,with object:[String:String])
    {
        student.name = object["name"]
        student.email = object["email"]
        student.contactNo = object["contactNo"]
        
        do{
            try! context?.save()
            print("Data Updated...!")
        }
        catch{
            print("Error while Updating")
        }
    }
}

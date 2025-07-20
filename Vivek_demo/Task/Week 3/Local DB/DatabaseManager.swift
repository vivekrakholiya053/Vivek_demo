//
//  DatabaseManager.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 19/07/25.
//

import Foundation
import CoreData
import UIKit

class DatabaseManager
{
    let context = (UIApplication.shared.delegate as? AppDelegate)?.persistentContainer.viewContext
    
    func saveFile(name:String,content:String)
    {
        let fileContext = Files(context: context!)
        fileContext.fileName = name
        fileContext.fileContent = content

        do {
            try context?.save()
            print("File Saved....!")
        } catch {
            print("Error while saving file..!")
        }
        
        let filename = "\(name).txt"
        let fileURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!.appendingPathComponent(filename)
        
        do{
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
        }
        catch{
            print("Error while Saving Files")
        }
        
    }
    
    func displayFiles() -> [Files]
    {
        let fetch = Files.fetchRequest()
        do{
            let result = try context?.fetch(fetch) ?? []
                    for file in result {
                        print("Fetched: \(file.fileName ?? "nil")")
                    }
            return result
        }catch{
            print("Error while displaying Files...!")
            return []
        }
    }
    
    func deleteFile(file: Files) {
        context?.delete(file)
        do {
            try context?.save()
            print("File deleted successfully.")
        } catch {
            print("Error while deleting file: \(error.localizedDescription)")
        }
            
    }
    
    func updateFileDetail(index:Files, object:[String:String])
    {
        index.fileName = object["name"]
        index.fileContent = object["content"]
        
        do{
            try context?.save()
            print("Files detail Updated..!")
        }catch{
            print("Error while Updating..!")
        }
        
    }

    
}

//
//  localDBViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 16/07/25.
//

import UIKit
import CoreData

class localDBViewController: UIViewController,UITextFieldDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    var filesDetails = [Files]()
    var manager = DatabaseManager()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        filesDetails = manager.displayFiles()
        tableView.reloadData()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnAdd(_ sender: UIButton) {
        let addFileVC = self.storyboard?.instantiateViewController(withIdentifier: "AddFileViewController") as! AddFileViewController
        
        self.navigationController?.pushViewController(addFileVC, animated: true)
    }
        
        
}

extension localDBViewController:UITableViewDelegate,UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if filesDetails.isEmpty {
            let label = UILabel()
            label.text = "No File Found..!"
            label.textAlignment = .center
            label.textColor = .black
            label.font = .systemFont(ofSize: 20)
            tableView.backgroundView = label
        } else {
            tableView.backgroundView = nil
        }
        return filesDetails.count
    }

    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell") as! FilesDetailTableViewCell
        cell.imgView.image = UIImage(named: "document")
        if let name = filesDetails[indexPath.row].fileName {
            cell.lblFiles.text = "\(name).txt"
        } else {
            cell.lblFiles.text = "Unnamed File.txt"
        }
        cell.btnDownload.tag = indexPath.row
        cell.btnDownload.addTarget(self, action: #selector(downloadFile(_:)), for: .touchUpInside)
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let fileToDelete = filesDetails[indexPath.row]
            manager.deleteFile(file: fileToDelete)
            filesDetails.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let updateFileVc = self.storyboard?.instantiateViewController(identifier: "UpdateFileViewController") as! UpdateFileViewController
        
        updateFileVc.index = filesDetails[indexPath.row]
        updateFileVc.name = filesDetails[indexPath.row].fileName!
        updateFileVc.content = filesDetails[indexPath.row].fileContent!
        
        
        self.navigationController?.pushViewController(updateFileVc, animated: true)
    }
    
    @objc func downloadFile(_ sender: UIButton) {
        let index = sender.tag
        let selectedFile = filesDetails[index]
        
        guard let fileName = selectedFile.fileName, let fileContent = selectedFile.fileContent else {
            print("Invalid file data")
            return
        }
        
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documentsURL.appendingPathComponent("\(fileName).txt")
        
        do {
            try fileContent.write(to: fileURL, atomically: true, encoding: .utf8)
            print("File saved at: \(fileURL.path)")
            
            let activityVC = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
            self.present(activityVC, animated: true)
            
        } catch {
            print("Error writing file: \(error)")
        }
    }


    

}


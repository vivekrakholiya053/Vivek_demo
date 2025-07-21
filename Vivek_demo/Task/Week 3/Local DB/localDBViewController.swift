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
        
        let alert = UIAlertController(title: "Add Student", message: "", preferredStyle: .alert)
        
        let contentView = UIViewController()
        contentView.preferredContentSize = CGSize(width: 250, height: 200)
        
        
        let labelname = UILabel()
        labelname.text = "File Name"
        labelname.font = UIFont.systemFont(ofSize: 14)
        labelname.textColor = .gray
        
        let fileName = UITextField()
        fileName.placeholder = "Enter File Name"
        fileName.borderStyle = .roundedRect
        fileName.keyboardType = .alphabet
        
        
        let labelContent = UILabel()
        labelContent.text = "File Content"
        labelContent.font = UIFont.systemFont(ofSize: 14)
        labelContent.textColor = .gray
        
        let fileContent = UITextView()
        fileContent.layer.borderWidth = 1
        fileContent.layer.borderColor = UIColor.systemGray4.cgColor
        fileContent.layer.cornerRadius = 5
        fileContent.font = UIFont.systemFont(ofSize: 14)
        fileContent.heightAnchor.constraint(equalToConstant: 80).isActive = true


        
        let stackView = UIStackView(arrangedSubviews: [ labelname, fileName, labelContent, fileContent])
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.view.addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: contentView.view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: contentView.view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.view.leadingAnchor, constant: 10),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.view.trailingAnchor, constant: -10)
        ])
        
        alert.setValue(contentView, forKey: "ContentViewController")
        
        let okButton = UIAlertAction(title: "Add", style: .default) { [self] _ in
            guard let FName = fileName.text, !FName.isEmpty else {
                showError(message: "File name is Empty..!", retryAlert: alert)
                return
            }
            
            guard let FContent = fileContent.text, !FContent.isEmpty else {
                showError(message: "File Content is Empty!", retryAlert: alert)
                return
            }
            
            manager.saveFile(name: FName, content: FContent)
            filesDetails = manager.displayFiles()
            tableView.reloadData()
        }
        
        let cancelButton = UIAlertAction(title: "cancel", style: .cancel)
        alert.addAction(okButton)
        alert.addAction(cancelButton)
        self.present(alert,animated: true)
    }
    
    func showError(message: String, retryAlert: UIAlertController) {
        let errorAlert = UIAlertController(title: "", message: message, preferredStyle: .alert)
        let addButton = UIAlertAction(title: "OK", style: .cancel) { _ in
            self.present(retryAlert, animated: true)
        }
        errorAlert.addAction(addButton)
        self.present(errorAlert, animated: true)
    }
    
//    @IBAction func btnDownload(_ sender: UIButton) {
//        let index = sender.tag
//            let selectedFile = filesDetails[index]
//
//            guard let fileName = selectedFile.fileName, let fileContent = selectedFile.fileContent else {
//                print("Invalid file data")
//                return
//            }
//
//            // Simulated download using timer
//            var progress = 0
//            Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { timer in
//                progress += 10
//                self.showDownloadProgressNotification(progress: progress)
//
//                if progress >= 100 {
//                    timer.invalidate()
//
//                    let fileManager = FileManager.default
//                    let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
//                    let fileURL = documentsURL.appendingPathComponent("\(fileName).txt")
//
//                    do {
//                        try fileContent.write(to: fileURL, atomically: true, encoding: .utf8)
//                        print("File saved at: \(fileURL.path)")
//
//                        // Final notification
//                        let content = UNMutableNotificationContent()
//                        content.title = "Download Complete"
//                        content.body = "\(fileName).txt saved to Files"
//                        content.sound = .default
//
//                        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
//                        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
//
//                        // Share file
//                        let activityVC = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
//                        self.present(activityVC, animated: true)
//
//                    } catch {
//                        print("Error writing file: \(error)")
//                    }
//                }
//            }
//    }
    
   
}

extension localDBViewController:UITableViewDelegate,UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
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

    
//    func showDownloadProgressNotification(progress: Int) {
//        let content = UNMutableNotificationContent()
//        content.title = "Downloading File"
//        content.body = "Progress: \(progress)%"
//        content.sound = .default
//        content.threadIdentifier = "fileDownload"
//
//        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
//        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
//    }
    

}


//
//  APIViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 23/07/25.
//

import UIKit

class APIViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    var std = [StudentData]()
    override func viewDidLoad() {
        super.viewDidLoad()
        getData()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tableView.reloadData()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func getData() {
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = self.view.center
        activityIndicator.color = .black
        activityIndicator.hidesWhenStopped = true
        self.view.addSubview(activityIndicator)
        
        activityIndicator.startAnimating()
        
        guard let url = URL(string: "http://192.168.29.41/blog/api/get_user_list") else {
            print("Invalid URL")
            activityIndicator.stopAnimating()
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                activityIndicator.stopAnimating()
            }
            if let error = error {
                print("Network error:", error.localizedDescription)
                return
            }
            guard let data = data else {
                print("No data received")
                return
            }
            
            do {
                let decoder = try JSONDecoder().decode(StudentRecord.self, from: data)
                self.std = decoder.data
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            } catch {
                print("Error decoding JSON:", error)
            }
        }.resume()
    }


    @IBAction func btnAdd(_ sender: UIButton) {
        let addVC = self.storyboard?.instantiateViewController(withIdentifier: "InsertDataViewController") as! InsertDataViewController
        addVC.delegate = self
        self.navigationController?.pushViewController(addVC, animated: true)
    }
    
    func deleteData(id:Int,completion:@escaping () ->())
    {
        let url = URL(string: "http://192.168.29.41/blog/api/delete_user")
        var request = URLRequest(url: url!)
        
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        
        let postString = "user_id=\(id)"
        request.httpBody = postString.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error deleting user: \(error.localizedDescription)")
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Delete response code: \(httpResponse.statusCode)")
                if httpResponse.statusCode == 200 {
                    completion()
                }
            }
            if let data = data, let responseString = String(data: data, encoding: .utf8) {
                print("Response: \(responseString)")
            }
            
        }.resume()
    }
}


extension APIViewController:UITableViewDelegate,UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return std.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell") as! APITableViewCell
        
        cell.lblName.text = std[indexPath.row].name
        cell.lblEmail.text = std[indexPath.row].email
        cell.imgView.kf.setImage(with:URL(string: std[indexPath.row].profile_pic))

        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        
        if editingStyle == .delete
        {
            let id = std[indexPath.row].user_id
            deleteData(id: id) {
                DispatchQueue.main.async {
                    self.std.remove(at: indexPath.row)
                    self.tableView.deleteRows(at: [indexPath], with: .fade)
                }
            }
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let detail = std[indexPath.row]
        let updateVC = self.storyboard?.instantiateViewController(withIdentifier: "UpdateDataViewController") as! UpdateDataViewController
        
        updateVC.delegate = self
        updateVC.id = detail.user_id
        updateVC.name = detail.name
        updateVC.email = detail.email
        updateVC.image = detail.profile_pic
        
        self.navigationController?.pushViewController(updateVC, animated: true)
    }
}

extension APIViewController:UpdateDataProvider,InsertDataProvider{
    func dataInsert() {
        getData()
        self.tableView.reloadData()
    }
    
    func dataUpdate() {
        getData()
    }
    
    
}

//
//  UserDefaultsViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 31/08/25.
//

import UIKit

class UserDefaultsViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    var user = [userModel]()
    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.register(UINib(nibName: "SaveDataTableViewCell", bundle: nil), forCellReuseIdentifier: "SaveDataTableViewCell")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getData()
        tableView.reloadData()
    }

    @IBAction func btnBack(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnAdd(_ sender: UIButton) {
        let detsilVc = self.storyboard?.instantiateViewController(withIdentifier: "SaveDataViewController") as? SaveDataViewController
        
        self.navigationController?.pushViewController(detsilVc!, animated: true)
    }
    
    func getData()
    {
        if let userData = UserDefaults.standard.value(forKey: "userDetails") as? Data
        {
            if let decoded = try? JSONDecoder().decode([userModel].self, from: userData) {
                user = decoded
            }else{
                print("Data not found in tableView..!")
            }
        }
    }
}

extension UserDefaultsViewController:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return user.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SaveDataTableViewCell") as! SaveDataTableViewCell
        
        cell.imgView.image = UIImage(named: "rec")
        cell.lblName.text = user[indexPath.row].name
        cell.lblContactNo.text = "\(user[indexPath.row].cno)"
        
        return cell
    }
    
    
}

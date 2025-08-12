//
//  SQliteViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 14/07/25.
//

import UIKit

class SQliteViewController: UIViewController{

    @IBOutlet weak var tableView: UITableView!
    let helper = DatabaseHelper()
    var students = [Student1]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        navigationController?.setNavigationBarHidden(true, animated: true)

    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        students = helper.getData()
        tableView.reloadData()
//        navigationItem.setHidesBackButton(true, animated: true)

    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnAdd(_ sender: UIButton) {

        let regiVC = self.storyboard?.instantiateViewController(withIdentifier: "RegistrationViewController") as! RegistrationViewController
        self.navigationController?.pushViewController(regiVC, animated: true)
    }
    
}
extension SQliteViewController:UITableViewDelegate,UITableViewDataSource
{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if students.isEmpty {
            let label = UILabel()
            label.text = "No Student's Records Found..!"
            label.textAlignment = .center
            label.textColor = .black
            label.font = .systemFont(ofSize: 20)
            tableView.backgroundView = label
        } else {
            tableView.backgroundView = nil
        }
        return students.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! TableViewCell
        cell.lnlName.text = students[indexPath.row].name
        cell.lblEmail.text = students[indexPath.row].email
        
        if let img = students[indexPath.row].image {
            cell.imgView?.image = img
           } else {
               cell.imgView?.image = UIImage(systemName: "person.circle") 
           }
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete
        {
            let student = students[indexPath.row]
            helper.delete(id: student.id)
            students.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let name = students[indexPath.row].name
        let email = students[indexPath.row].email
        let profile = students[indexPath.row].image
        
        let updateVC = self.storyboard?.instantiateViewController(withIdentifier: "UpdateStudentTableViewController") as! UpdateStudentTableViewController
        updateVC.id = students[indexPath.row].id
        updateVC.name = name
        updateVC.email = email
        updateVC.image = profile
        
        self.navigationController?.pushViewController(updateVC, animated: true)
    }
}

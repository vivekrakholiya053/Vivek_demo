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
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    func getData()
    {
        let url = URL(string: "http://192.168.29.42/blog/api/get_user_list")
        URLSession.shared.dataTask(with: url!) { data, response, error in
            
            if let data = data, error == nil{
                do{
                    let decoder = try JSONDecoder().decode(StudentRecord.self, from: data)
                    self.std = decoder.data
                    for data in self.std{
                        print(data.name)
                    }
                    DispatchQueue.main.async{
                        self.tableView.reloadData()
                    }
                }
                catch{
                    print("Error while decoding Json data")
                }
            }
        }.resume()
    }
    
    func loadImage(from urlString:String,completionHandler: @escaping (_ data:Data) -> ())
    {
        guard let url = URL(string: urlString) else {return}
        URLSession.shared.dataTask(with: url) { data, response, error in
            if error != nil{
                print("Error fetching the image! 😢")
            }
            else{
                completionHandler(data!)
            }
        }.resume()
    }
    @IBAction func btnAdd(_ sender: UIButton) {
        let addVC = self.storyboard?.instantiateViewController(withIdentifier: "InsertDataViewController") as! InsertDataViewController
        self.navigationController?.pushViewController(addVC, animated: true)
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
        loadImage(from: std[indexPath.row].profile_pic) { data in
            if let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    cell.imgView.image = image
                }
            }
        }

        return cell
    }
    
    
}

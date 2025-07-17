    //
    //  TableViewController.swift
    //  Vivek_demo
    //
    //  Created by DREAMWORLD on 02/07/25.
    //

    import UIKit

    class TableViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
        
        var Arr = ["Apple","Banana","Mango","Orange","charry"]

        @IBOutlet weak var tableView: UITableView!
        override func viewDidLoad() {
            super.viewDidLoad()
            self.title = "Table View"
            
            tableView.delegate = self
            tableView.dataSource = self
            tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
            
        }


        func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
            return Arr.count
        }
        
        func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell")
            cell?.textLabel?.text = Arr[indexPath.row]
            return cell!
        }

        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            let index = tableView.cellForRow(at: indexPath)
            index?.contentView.backgroundColor = .red
            
        }
        func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
            let index = tableView.cellForRow(at: indexPath)
            index?.contentView.backgroundColor = .white
        }
        
        
//        func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//            if indexPath.row == 0
//            {
//                return 150
//            }
//            else{
//                return 60
//            }
//        }
        
        func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
            let deleteAction  = UIContextualAction(style: .destructive, title: "Delete"){ _,_,_ in}
            let insertAction  = UIContextualAction(style: .normal, title: "Insert"){ _,_,_ in}
            let configuration = UISwipeActionsConfiguration(actions: [deleteAction,insertAction])
            return configuration
        }
        
        func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
            let editAction  = UIContextualAction(style: .normal, title: "Edit"){ _,_,_ in}
            editAction.backgroundColor = .blue
            let configuration = UISwipeActionsConfiguration(actions: [editAction])
            return configuration
        }
    }

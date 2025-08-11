import UIKit
class MenuListController: UITableViewController {

    let items = ["Home", "Profile", "Settings", "Logout"]
    let icons = ["house.fill", "person.crop.circle", "gear", "arrowshape.turn.up.left"]

    weak var parentController: CustomSliderViewController?

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.backgroundColor = UIColor.systemGray6
        tableView.separatorStyle = .none
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "menuCell")
        tableView.rowHeight = 60
        tableView.alpha = 0
        UIView.animate(withDuration: 0.5) {
            self.tableView.alpha = 1
        }
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "menuCell", for: indexPath)
        cell.textLabel?.text = items[indexPath.row]
        cell.textLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        cell.textLabel?.textColor = .label
        cell.backgroundColor = .clear
        cell.imageView?.image = UIImage(systemName: icons[indexPath.row])
        cell.imageView?.tintColor = .systemBlue
        let bgView = UIView()
        bgView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
        bgView.layer.cornerRadius = 12
        cell.selectedBackgroundView = bgView
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let selected = items[indexPath.row]
        switch selected {
        case "Home":
            parentController?.switchToChildView(withIdentifier: "HomeDrawerViewController")
        case "Profile":
            parentController?.switchToChildView(withIdentifier: "ProfileDrawerViewController")
        case "Settings":
            parentController?.switchToChildView(withIdentifier: "SettingDrawerViewController")
        case "Logout":
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3){
                self.parentController?.navigationController?.popViewController(animated: true)
            }
            break
        default:
            break
        }
        parentController?.dismiss(animated: true)
    }
}

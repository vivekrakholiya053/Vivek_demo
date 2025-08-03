import UIKit
import SideMenu

class CustomSliderViewController: UIViewController {
    var menu: SideMenuNavigationController?

    override func viewDidLoad() {
        super.viewDidLoad()

        let menuVC = MenuListController()
        menuVC.parentController = self
        menu = SideMenuNavigationController(rootViewController: menuVC)
        menu?.leftSide = true
        menu?.setNavigationBarHidden(true, animated: false)

        SideMenuManager.default.leftMenuNavigationController = menu
        SideMenuManager.default.addPanGestureToPresent(toView: self.view)

        switchToChildView(withIdentifier: "HomeDrawerViewController")
    }

    @IBAction func btnDrawer(_ sender: UIButton) {
        present(menu!, animated: true, completion: nil)
    }

    func switchToChildView(withIdentifier identifier: String) {
        for child in children {
            child.willMove(toParent: nil)
            child.view.removeFromSuperview()
            child.removeFromParent()
        }

        if let newVC = storyboard?.instantiateViewController(withIdentifier: identifier) {
            addChild(newVC)
            newVC.view.frame = view.bounds
            view.addSubview(newVC.view)
            newVC.didMove(toParent: self)
        } else {
            print("❌ View controller with ID \(identifier) not found")
        }
    }
}


extension UIViewController {
    func parent<T: UIViewController>(ofType type: T.Type) -> T? {
        var current = self.parent
        while current != nil {
            if let match = current as? T {
                return match
            }
            current = current?.parent
        }
        return nil
    }
}

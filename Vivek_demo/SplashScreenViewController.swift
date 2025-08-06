import UIKit

class SplashScreenViewController: UIViewController {
    
    @IBOutlet weak var lblWelcome: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        lblWelcome.text = ""
        let titleText = "Welcome"
        var charIndex = 0.0
        
        for letter in titleText {
            Timer.scheduledTimer(withTimeInterval: 0.2 * charIndex, repeats: false) { _ in
                self.lblWelcome.text?.append(letter)
            }
            charIndex += 1
        }
        
        self.view.backgroundColor = UIColor.white
        
        UIView.animate(withDuration: 1.5, delay: 0.0, options: .curveEaseInOut, animations: {
            self.view.backgroundColor = UIColor(red: 0.6, green: 0.8, blue: 1.0, alpha: 1.0)
        }) { _ in
        }
        
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let mainVC = storyboard.instantiateViewController(withIdentifier: "ViewController") as! ViewController
            
            mainVC.modalPresentationStyle = .fullScreen
            if let navigationController = self.navigationController {
                UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseOut, animations: {
                    self.view.alpha = 0
                }) { _ in
                    navigationController.pushViewController(mainVC, animated: true)
                }
            } else {
                print("Error: SplashScreenViewController is not embedded in a UINavigationController. Cannot push.")
                self.present(mainVC, animated: true, completion: nil) 
            }
        }
    }
}

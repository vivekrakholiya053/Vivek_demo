import UIKit

class SplashScreenViewController: UIViewController {
    
    @IBOutlet weak var lblWelcome: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        lblWelcome.text = ""
        let titleText = "Welcome"
        var charIndex = 0.0
        
        // Typewriter effect for "Welcome"
        for letter in titleText {
            Timer.scheduledTimer(withTimeInterval: 0.2 * charIndex, repeats: false) { _ in
                self.lblWelcome.text?.append(letter)
            }
            charIndex += 1
        }
        
        // --- NEW ANIMATION: Background Color Change ---
        self.view.backgroundColor = UIColor.white // Start with white (or any color)
        
        UIView.animate(withDuration: 1.5, delay: 0.0, options: .curveEaseInOut, animations: {
            // Change to another color, e.g., a light blue
            self.view.backgroundColor = UIColor(red: 0.6, green: 0.8, blue: 1.0, alpha: 1.0)
        }) { _ in
            // Optional: Change to a third color or revert after a delay
        }
        
        // ---
        
        // Navigate to Main VC after a delay (adjust delay if needed for animations)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let mainVC = storyboard.instantiateViewController(withIdentifier: "ViewController") as! ViewController
            
            mainVC.modalPresentationStyle = .fullScreen
            if let navigationController = self.navigationController {
                // Optionally, you can animate the splash screen fade out before pushing
                UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseOut, animations: {
                    self.view.alpha = 0 // Fade out the splash screen view
                }) { _ in
                    navigationController.pushViewController(mainVC, animated: true)
                }
            } else {
                // Fallback if not embedded in a navigation controller (e.g., if it's the root)
                // In this case, 'present' is usually the only option for initial setup.
                print("Error: SplashScreenViewController is not embedded in a UINavigationController. Cannot push.")
                self.present(mainVC, animated: true, completion: nil) // Keep present as a fallback
            }
        }
    }
}

import UIKit

class AnimatedLoginViewController: UIViewController {

    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginButton: UIButton!
    @IBOutlet weak var logoImageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        [logoImageView, titleLabel, subtitleLabel, emailTextField, passwordTextField, loginButton].forEach {
            $0?.alpha = 0
            $0?.transform = CGAffineTransform(translationX: 0, y: -50)
        }
        
        logoImageView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        passwordTextField.isSecureTextEntry = true

        setupPasswordToggle()
        animateEntrance()
    }
    func setupPasswordToggle() {
        let passwordToggleButton = UIButton(type: .custom)
        let eyeImage = UIImage(systemName: "eye.slash.fill")
        passwordToggleButton.setImage(eyeImage, for: .normal)
        passwordToggleButton.tintColor = .systemGray
        
        let eyeContainerView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 20))
        passwordToggleButton.frame = eyeContainerView.bounds
        eyeContainerView.addSubview(passwordToggleButton)
        
        passwordTextField.rightView = eyeContainerView
        passwordTextField.rightViewMode = .always
        
        passwordToggleButton.addTarget(self, action: #selector(togglePasswordVisibility), for: .touchUpInside)
    }
    
    @objc func togglePasswordVisibility(_ sender: UIButton) {
        passwordTextField.isSecureTextEntry.toggle()
        
        if passwordTextField.isSecureTextEntry {
            sender.setImage(UIImage(systemName: "eye.slash.fill"), for: .normal)
        } else {
            sender.setImage(UIImage(systemName: "eye.fill"), for: .normal)
        }
    }

    func animateEntrance() {
        UIView.animate(withDuration: 0.8, delay: 0.2, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: [], animations: {
            self.loginButton.alpha = 1
            self.loginButton.transform = .identity
        })

        UIView.animate(withDuration: 0.6, delay: 0.4, options: [], animations: {
            self.emailTextField.alpha = 1
            self.emailTextField.transform = .identity
        })

        UIView.animate(withDuration: 0.6, delay: 0.5, options: [], animations: {
            self.passwordTextField.alpha = 1
            self.passwordTextField.transform = .identity
        })

        UIView.animate(withDuration: 0.5, delay: 0.6, options: [], animations: {
            self.titleLabel.alpha = 1
            self.titleLabel.transform = .identity
        })

        UIView.animate(withDuration: 0.5, delay: 0.7, options: [], animations: {
            self.subtitleLabel.alpha = 1
            self.subtitleLabel.transform = .identity
        })

        UIView.animate(withDuration: 0.6,
                       delay: 0.8,
                       usingSpringWithDamping: 0.6,
                       initialSpringVelocity: 0,
                       options: [],
                       animations: {
            self.logoImageView.alpha = 1
            self.logoImageView.transform = .identity
        })
    }
    
    @IBAction func loginButtonTapped(_ sender: UIButton) {
        let email = emailTextField.text ?? ""
        let password = passwordTextField.text ?? ""

        if email == "admin@gmail.com" && password == "1234" {
            let originalColor = loginButton.backgroundColor
            UIView.animate(withDuration: 0.2, animations: {
                self.loginButton.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
            }) { _ in
                UIView.animate(withDuration: 0.4, delay: 0.5, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: [], animations: {
                    self.loginButton.transform = .identity
                    self.loginButton.setTitle("Success ✅", for: .normal)
                })
            }
        }
        else if email.isEmpty == true && password.isEmpty == true{
            pulseAndFlashRed(emailTextField)
            pulseAndFlashRed(passwordTextField)
        }
        else if email.isEmpty == true{
            pulseAndFlashRed(emailTextField)
            
        }else if password.isEmpty == true
        {
            pulseAndFlashRed(passwordTextField)
        }
        else {
            let originalColor = loginButton.backgroundColor
            UIView.animate(withDuration: 0.2, animations: {
                self.loginButton.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
            }) { _ in
                UIView.animate(withDuration: 0.4, delay: 0.5, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: [], animations: {
                    self.loginButton.transform = .identity
                    self.loginButton.setTitle("Wrong Email or Password", for: .normal)
                })
            }
        }
    }

    func pulseAndFlashRed(_ view: UIView) {
        let originalBorderColor = view.layer.borderColor
        let originalBorderWidth = view.layer.borderWidth
        view.layer.borderColor = UIColor.systemRed.cgColor
        
        view.layer.borderWidth = 2.0
        
        UIView.animate(withDuration: 0.2, animations: {
            view.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                view.transform = .identity
                view.layer.borderColor = originalBorderColor
                view.layer.borderWidth = originalBorderWidth
            }
        }
    }

    func shake(_ view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.6
        animation.values = [-10, 10, -8, 8, -5, 5, 0]
        view.layer.add(animation, forKey: "shake")
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}

import UIKit
import IQKeyboardManagerSwift

protocol InsertDataProvider{
    func dataInsert()
}

class InsertDataViewController: UIViewController, UIImagePickerControllerDelegate & UINavigationControllerDelegate, UITextFieldDelegate {

    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtName: UITextField!
    @IBOutlet weak var imgView: UIImageView!

    var delegate:InsertDataProvider?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        imgView.layer.cornerRadius = imgView.frame.size.width / 2
        imgView.clipsToBounds = true
        imgView.isUserInteractionEnabled = true

        txtName.delegate = self
        txtEmail.delegate = self
        txtEmail.keyboardType = .emailAddress

        let gesture = UITapGestureRecognizer(target: self, action: #selector(openGallery))
        imgView.addGestureRecognizer(gesture)
    }
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }

    @IBAction func btnAdd(_ sender: UIButton) {
        if !checkEmpty() {
            addUser()
        }
        else{
            self.navigationController?.popViewController(animated: true)
        }
    }

    @objc func openGallery() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .savedPhotosAlbum
        self.present(picker, animated: true)
        IQKeyboardManager.shared.resignFirstResponder() // Keyboard hide kare
        IQKeyboardManager.shared.isEnabled = false
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let image = info[.originalImage] as? UIImage {
            imgView.image = image
        }
        picker.dismiss(animated: true)
    }
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
            IQKeyboardManager.shared.isEnabled = true       // Enable wapas
            return true
        }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    func currentDate() -> String {
        let formatter = ISO8601DateFormatter()
        return formatter.string(from: Date())
    }

    func addUser() {
        guard let name = txtName.text,
              let email = txtEmail.text,
              let image = imgView.image,
              let imageData = image.jpegData(compressionQuality: 0.8) else {
            print("Validation failed")
            return
        }

        guard let url = URL(string: "http://192.168.29.41/blog/api/add_user") else {
            print("Invalid URL")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        let params = [
            "name": name,
            "email": email,
            "created_at": currentDate()
        ]

        for (key, value) in params {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }

        let filename = "profile_pic\(Int(Date().timeIntervalSince1970)).jpg"
        let mimeType = "image/jpeg"
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"profile_pic\"; filename=\"\(filename)\"\r\n")
        body.append("Content-Type: \(mimeType)\r\n\r\n")
        body.append(imageData)
        body.append("\r\n")

        body.append("--\(boundary)--\r\n")
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("Status code: \(httpResponse.statusCode)")
                DispatchQueue.main.async {
                    let activityIndicator = UIActivityIndicatorView(style: .large)
                    activityIndicator.center = self.view.center
                    activityIndicator.color = .black
                    activityIndicator.hidesWhenStopped = true
                    self.view.addSubview(activityIndicator)
                    
                    activityIndicator.startAnimating()
                    self.delegate?.dataInsert()
                    self.navigationController?.popViewController(animated: true)
                }
            }

            if let data = data, let responseString = String(data: data, encoding: .utf8) {
                print("Response: \(responseString)")
            }
        }.resume()
    }

    func checkEmpty() -> Bool {
        if txtName.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Please enter your name")
            return true
        }

        if txtEmail.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "please enter your email")
            return true
        }

        if txtEmail.text?.isValidEmail == false {
            showAlert(title: "Alert!", message: "Please enter a valid email address")
            return true
        }

        if imgView.image == UIImage(systemName: "person.circle") {
            showAlert(title: "Alert!", message: "Please select a profile picture")
            return true
        }

        return false
    }

    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}

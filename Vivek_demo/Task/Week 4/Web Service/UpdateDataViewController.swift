import UIKit

class UpdateDataViewController: UIViewController, UITextFieldDelegate, UIImagePickerControllerDelegate & UINavigationControllerDelegate {

    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var txtEmail: UITextField!
    @IBOutlet weak var txtName: UITextField!

    var id: Int = 0
    var name: String = ""
    var email: String = ""
    var image: String = ""

    override func viewDidLoad() {
        super.viewDidLoad()

        imgView.layer.cornerRadius = imgView.frame.size.height / 2
        imgView.clipsToBounds = true
        imgView.isUserInteractionEnabled = true
        imgView.image = UIImage(systemName: "person")

        txtName.delegate = self
        txtEmail.delegate = self
        txtEmail.keyboardType = .emailAddress

        txtName.text = name
        txtEmail.text = email

        if let url = URL(string: image) {
            URLSession.shared.dataTask(with: url) { data, response, error in
                if let data = data, let img = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self.imgView.image = img
                    }
                }
            }.resume()
        }

        let gesture = UITapGestureRecognizer(target: self, action: #selector(openGallery))
        imgView.addGestureRecognizer(gesture)
    }

    @objc func openGallery() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .savedPhotosAlbum
        self.present(picker, animated: true)
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let selectedImage = info[.originalImage] as? UIImage {
            imgView.image = selectedImage
        }
        picker.dismiss(animated: true)
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }

    @IBAction func btnUpdate(_ sender: UIButton) {
        if !checkEmpty() {
            updateData()
            self.navigationController?.popViewController(animated: true)
        }
    }

    func updateData() {
        guard let updatedName = txtName.text,
              let updatedEmail = txtEmail.text else {
            print("Invalid name/email")
            return
        }

        var imageData: Data? = nil
        if let image = imgView.image {
            imageData = image.jpegData(compressionQuality: 0.8)
        }

        let boundary = "Boundary-\(UUID().uuidString)"
        guard let url = URL(string: "http://192.168.29.42/blog/api/edit_user_details") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        let params = [
            "user_id": "\(id)",
            "name": updatedName,
            "email": updatedEmail
        ]

        for (key, value) in params {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }

        if let imageData = imageData {
            let filename = "profile_pic_\(Int(Date().timeIntervalSince1970)).jpg"
            let mimeType = "image/jpeg"

            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"profile_pic\"; filename=\"\(filename)\"\r\n")
            body.append("Content-Type: \(mimeType)\r\n\r\n")
            body.append(imageData)
            body.append("\r\n")
        }

        body.append("--\(boundary)--\r\n")
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("Status Code: \(httpResponse.statusCode)")
            }

            if let data = data, let responseString = String(data: data, encoding: .utf8) {
                print("Response: \(responseString)")
            }
        }.resume()
    }

    func checkEmpty() -> Bool {
        if txtName.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Name field is empty")
            return true
        }

        if txtEmail.text?.isEmpty == true {
            showAlert(title: "Alert!", message: "Email field is empty")
            return true
        }

        if txtEmail.text?.isValidEmail == false {
            showAlert(title: "Alert!", message: "Please enter a valid email address")
            return true
        }

        if imgView.image == UIImage(systemName: "person") {
            showAlert(title: "Alert!", message: "Please select a profile picture")
            return true
        }

        return false
    }

    func showAlert(title: String, message: String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }
    }
}


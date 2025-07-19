//
//  Week2ViewController.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 04/07/25.
//

import UIKit
import AVFoundation

class Week2ViewController: UIViewController, UIImagePickerControllerDelegate & UINavigationControllerDelegate {

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: true)

    }
    
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func btnTabbar(_ sender: UIButton) {
        
        let tabbar = TabbarViewController()
        self.navigationController?.pushViewController(tabbar, animated:true)
    }
    @IBAction func btnDataPass(_ sender: UIButton) {
        let dataPass = DataPassViewController()
        self.navigationController?.pushViewController(dataPass, animated: true)
    }
    
    
    @IBAction func btnCamera(_ sender: UIButton) {
//        let cameraVC = CameraViewController()
//        self.navigationController?.pushViewController(cameraVC, animated: true)
       
        checkPermission()
    }
    
    func presentCamera()
        {
            let alert = UIAlertController(title: "Error", message: "Camera access is denied", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "cancel", style: .cancel))
            alert.addAction(UIAlertAction(title: "Setting", style: .default){
                _ in
                if let url = URL(string: UIApplication.openSettingsURLString)
                {
                    UIApplication.shared.open(url,options: [:])
                }
            })
            present(alert, animated: true)
        }
    
        func checkPermission()
        {
            let authStatus = AVCaptureDevice.authorizationStatus(for: .video)
            switch authStatus{
            case .denied:
                print("Access Denied")
                presentCamera()
                break
            case .restricted:
                print("User dont allow")
                break
            case .authorized:
                print("Access granted")
                let storyboard = UIStoryboard(name: "CameraViewController", bundle: nil)
                let cameraVC = storyboard.instantiateViewController(withIdentifier: "CameraViewController")
                self.navigationController?.pushViewController(cameraVC, animated: true)
                break
            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video){
                    (success) in
                    if success {
                        print("Permission Granted")
                    }
                    else{
                        print("Permission not granted")
                    }
                }
            @unknown default: break
            }
    
            func openGallery()
            {
                let imagePicker = UIImagePickerController()
                imagePicker.delegate = self
                imagePicker.sourceType = UIImagePickerController.SourceType.camera
                self.present(imagePicker, animated: true)
            }
        }
    
}

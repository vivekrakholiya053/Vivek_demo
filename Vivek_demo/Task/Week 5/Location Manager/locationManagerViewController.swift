//
//  locationManagerViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 26/07/25.
//

import UIKit
import CoreLocation
import MapKit
import GoogleMaps
import GooglePlaces

class locationManagerViewController: UIViewController{

    @IBOutlet weak var txtFrom: UITextField!
    @IBOutlet weak var txtTo: UITextField!
    @IBOutlet weak var mapLocateView: UIView!
    let regionInMeter : Double = 1000
    let locationManager = CLLocationManager()
    let marker = GMSMarker()
    var mapView: GMSMapView!

    override func viewDidLoad() {
        super.viewDidLoad()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        
        let camera = GMSCameraPosition.camera(withLatitude: 21.1702, longitude: 72.8311, zoom: 6.0)
           mapView = GMSMapView.map(withFrame: mapLocateView.bounds, camera: camera)
           mapView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
           mapView.delegate = self
           mapLocateView.addSubview(mapView)
           
           checkLocationAuthorization()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func openLocationSetting() {
        let alert = UIAlertController(
            title: "Location Permission Required",
            message: "Location access is denied. Please enable it in Settings.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString),
               UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        })
        
        present(alert, animated: true)
    }

    func checkLocationAuthorization() {
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .restricted:
            showAlert(title: "Alert!", message: "Location access is restricted.")
        case .denied:
            openLocationSetting()
        @unknown default:
            break
        }
    }
    func showAlert(title:String,message:String) {
            let alert = UIAlertController(title: title,
                                          message: message,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK",
                                          style: .default))
            present(alert, animated: true)
    }
    
    
    @IBAction func btnSearch(_ sender: UIButton) {
    }
}


extension locationManagerViewController:GMSMapViewDelegate,CLLocationManagerDelegate
{
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        guard status == .authorizedWhenInUse else{ return }
        
        locationManager.startUpdatingLocation()
        mapView.isMyLocationEnabled = true
        mapView.settings.myLocationButton = true
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        
        guard let location = locations.first else {
            return
        }
        
        mapView.camera = GMSCameraPosition(target: location.coordinate, zoom: 15, bearing: 0, viewingAngle: 0)
        
        locationManager.stopUpdatingLocation()
        
    }
}



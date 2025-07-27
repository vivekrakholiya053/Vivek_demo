//
//  locationManagerViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 26/07/25.
//

import UIKit
import CoreLocation
import MapKit

class locationManagerViewController: UIViewController{

    @IBOutlet weak var mapView: MKMapView!
    let regionInMeter : Double = 1000
    let locationManager = CLLocationManager()
    let annotation = MKPointAnnotation()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
           
        checkLocationServices()
    }
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func centerViewOnUserLocation()
    {
        if let location = locationManager .location?.coordinate{
            let region = MKCoordinateRegion.init(center: location,latitudinalMeters: regionInMeter,longitudinalMeters: regionInMeter)
            mapView.setRegion(region, animated: true)
        }
    }
    func checkLocationServices() {
        if CLLocationManager.locationServicesEnabled() {
            checkLocationAuthorization()
        } else {
            showAlert(title: "Error", message: "Location Services are disabled.")
        }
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
            mapView.showsUserLocation = true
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
}

extension locationManagerViewController:CLLocationManagerDelegate{
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {

        let center = CLLocationCoordinate2DMake(21.1702,72.8311)
        annotation.coordinate = center
        annotation.title = "Surat"
        let region = MKCoordinateRegion(center: annotation.coordinate, latitudinalMeters: regionInMeter, longitudinalMeters: regionInMeter)
        mapView.setRegion(region, animated: true)
        mapView.addAnnotation(annotation)
        mapView.mapType = .satellite
        locationManager.stopUpdatingLocation()

    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        checkLocationAuthorization()
    }
    
    func showAlert(title:String,message:String) {
            let alert = UIAlertController(title: title,
                                          message: message,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK",
                                          style: .default))
            present(alert, animated: true)
    }
}

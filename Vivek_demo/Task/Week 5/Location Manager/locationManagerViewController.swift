//
//  locationManagerViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 26/07/25.
//

import UIKit
import CoreLocation
import GoogleMaps
import GooglePlaces
import MapKit

class locationManagerViewController: UIViewController,GMSMapViewDelegate {
    
    @IBOutlet weak var fromImage: UIImageView!
    @IBOutlet weak var toImage: UIImageView!
    @IBOutlet weak var txtFrom: UITextField!
    @IBOutlet weak var txtTo: UITextField!
    @IBOutlet weak var mapLocateView: UIView!
    
    private var currentPolyline: GMSPolyline?
    var fromLocation: CLLocationCoordinate2D?
    var toLocation: CLLocationCoordinate2D?
    var activeTextField: UITextField?
    var fromMarker : GMSMarker?
    var toMarker : GMSMarker?
    let geocoder = CLGeocoder()
    private let locationManager = CLLocationManager()
    private var mapView: GMSMapView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupLocationManager()
        setupMapView()
    }
    
    
    private func setupUI() {
        txtFrom.delegate = self
        txtTo.delegate = self
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        checkLocationAuthorization()
    }
    
    private func setupMapView() {
        
        let camera = GMSCameraPosition.camera(withLatitude: 21.1702, longitude: 72.8311, zoom: 6.0)
        mapView = GMSMapView.map(withFrame: mapLocateView.bounds, camera: camera)
        mapView.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        mapLocateView.addSubview(mapView)
        mapView.delegate = self
    }
    
    
    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    func checkLocationAuthorization() {
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .restricted, .denied:
            openLocationSetting()
        @unknown default:
            break
        }
    }
    
    private func openLocationSetting() {
        let alert = UIAlertController(
            title: "Location Permission Required",
            message: "Location access is denied. Please enable it in Settings.",
            preferredStyle: .alert
        )
        
        let settingsAction = UIAlertAction(title: "Settings", style: .default) { _ in
            guard let settingsURL = URL(string: UIApplication.openSettingsURLString),
                  UIApplication.shared.canOpenURL(settingsURL) else { return }
            UIApplication.shared.open(settingsURL)
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(settingsAction)
        present(alert, animated: true)
    }
    
    func mapView(_ mapView: GMSMapView, didTapAt coordinate: CLLocationCoordinate2D) {
        
        let geoCoder = GMSGeocoder()
        geoCoder.reverseGeocodeCoordinate(coordinate) { response, error in
            
            guard error == nil,
                  let result = response?.firstResult(),
                  let addressLines = result.lines,
                  let address = addressLines.first else {
                print("Failed to get address")
                return
            }
            
            DispatchQueue.main.async {
                if let active = self.txtTo {
                    active.text = address
                    
                    let marker = GMSMarker()
                    marker.position = coordinate
                    
                    if active == self.txtTo {
                        self.toMarker?.map = nil
                        self.toLocation = coordinate
                        marker.icon = UIImage(named: "greenGPS")
                        marker.map = self.mapView
                        self.toMarker = marker
                    }
                    
                    self.moveCamera(to: coordinate, zoom: 18)
                    self.activeTextField = nil
                    self.direction()
                }
            }
        }
    }
    
    func direction()
    {
        print("Direction button tapped..!")
        guard let origin = fromLocation, let destination = toLocation else { return }

        let originString = "\(origin.latitude),\(origin.longitude)"
        let destinationString = "\(destination.latitude),\(destination.longitude)"
        let apikey = "AIzaSyCpLJbuUUF_cM7UIcSTIJy7-TA3zRAvC3I"

        let directionURL = "https://maps.googleapis.com/maps/api/directions/json?origin=\(originString)&destination=\(destinationString)&mode=driving&key=\(apikey)"

        guard let url = URL(string: directionURL) else { return }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Direction API error: \(error)")
                return
            }

            guard let data = data else { return }
            do {
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                print("Full JSON Response: \(json ?? [:])")
                
                guard
                    let routes = json?["routes"] as? [[String: Any]],
                    let route = routes.first,
                    let overviewPolyline = route["overview_polyline"] as? [String: Any],
                    let points = overviewPolyline["points"] as? String
                else {
                    print("Failed to parse directions")
                    return
                }

                DispatchQueue.main.async {
                    self.drawPath(from: points)
                }
                if let status = json?["status"] as? String, status != "OK" {
                    print("Google Directions API status: \(status)")
                    if let errorMessage = json?["error_message"] as? String {
                        print("Error message: \(errorMessage)")
                    }
                    return
                }

            } catch {
                print("JSON parse error: \(error)")
            }

        }.resume()
    }
    
    @IBAction func btnDirection(_ sender: UIButton) {
        direction()
        
    }
    
    private func drawPath(from polyStr: String) {
           currentPolyline?.map = nil
           
           let path = GMSPath(fromEncodedPath: polyStr)
           let polyline = GMSPolyline(path: path)
           polyline.strokeWidth = 5.0
           polyline.strokeColor = .systemBlue
           polyline.map = mapView
           
           currentPolyline = polyline
       }

}


extension locationManagerViewController: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.startUpdatingLocation()
            mapView.isMyLocationEnabled = true
            mapView.settings.myLocationButton = true
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        
        let coordinate = location.coordinate
        fromLocation = coordinate
        
        moveCamera(to: coordinate, zoom: 18)
        reverseGeocode(coordinate, into: txtFrom)
        
        locationManager.stopUpdatingLocation()
    }
    
    
}


extension locationManagerViewController {
    private func moveCamera(to location: CLLocationCoordinate2D, zoom: Float) {
        let camera = GMSCameraPosition.camera(withLatitude: location.latitude, longitude: location.longitude, zoom: zoom)
        mapView.animate(to: camera)
    }
    
    private func reverseGeocode(_ location: CLLocationCoordinate2D, into textField: UITextField) {
        let geoCoder = GMSGeocoder()
        geoCoder.reverseGeocodeCoordinate(location) { response, error in
            guard error == nil,
                  let place = response?.firstResult(),
                  let lines = place.lines,
                  let firstLine = lines.first else {
                return
            }
            textField.text = firstLine
        }
    }
}


extension locationManagerViewController: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        activeTextField = textField
        
        let autocompleteController = GMSAutocompleteViewController()
        autocompleteController.delegate = self
        
        present(autocompleteController, animated: true, completion: nil)
        
        return false
    }
}

extension locationManagerViewController: GMSAutocompleteViewControllerDelegate {
    func viewController(_ viewController: GMSAutocompleteViewController, didAutocompleteWith place: GMSPlace) {
        dismiss(animated: true, completion: nil)
        
        DispatchQueue.main.async {
            guard let activeTextField = self.activeTextField else { return }
            
            activeTextField.text = place.formattedAddress
            
            let marker = GMSMarker()
            marker.position = place.coordinate
            
            if activeTextField == self.txtFrom {
                self.fromLocation = place.coordinate
                self.fromMarker?.map = nil
                marker.icon = UIImage(named: "redGPS")
                marker.map = self.mapView
                self.fromMarker = marker
            } else if activeTextField == self.txtTo {
                self.toLocation = place.coordinate
                self.toMarker?.map = nil
                marker.icon = UIImage(named: "greenGPS")
                marker.map = self.mapView
                self.toMarker = marker
            }
            
            marker.map = self.mapView
            self.moveCamera(to: place.coordinate, zoom: 18)
            
            self.activeTextField = nil
        }
        
    }
    
    func viewController(_ viewController: GMSAutocompleteViewController, didFailAutocompleteWithError error: Error) {
        print("Error: \(error.localizedDescription)")
        dismiss(animated: true, completion: nil)
    }
    
    func wasCancelled(_ viewController: GMSAutocompleteViewController) {
        dismiss(animated: true, completion: nil)
    }
}

//
//  locationManagerViewController.swift
//  Vivek_demo
//
//  Created by Rakholiya vivek on 26/07/25.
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
    
    var fromLocation: CLLocationCoordinate2D?
    var toLocation: CLLocationCoordinate2D?
    var activeTextField: UITextField?
    var fromMarker : GMSMarker?
    var toMarker : GMSMarker?
    let geocoder = CLGeocoder()
    private let locationManager = CLLocationManager()
    private var mapView: GMSMapView!
    
    // Add a variable for the polyline to clear it before drawing a new one
    var polyline: GMSPolyline?
    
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
        mapView.delegate = self
        mapLocateView.addSubview(mapView)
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
        
        // This logic is flawed. You are only setting the 'to' address.
        // It should check which text field is active and set the corresponding location.
        // Since you are presenting an autocomplete view controller, this tap gesture logic is for setting the location from the map.
        // I will modify this to check the active text field.
        
        let geoCoder = GMSGeocoder()
        geoCoder.reverseGeocodeCoordinate(coordinate) { response, error in
            
            guard error == nil,
                  let result = response?.firstResult(),
                  let addressLines = result.lines else {
                print("Failed to get address from tap")
                return
            }
            
            let address = addressLines.joined(separator: ", ") // Join all lines for a more complete address
            
            DispatchQueue.main.async {
                // Check which text field is currently active or should be set
                if self.activeTextField == self.txtFrom {
                    self.txtFrom.text = address
                    self.fromLocation = coordinate
                    self.fromMarker?.map = nil
                    let marker = GMSMarker(position: coordinate)
                    marker.icon = UIImage(named: "redGPS")
                    marker.map = self.mapView
                    self.fromMarker = marker
                } else { // Assume txtTo is the default or active one
                    self.txtTo.text = address
                    self.toLocation = coordinate
                    self.toMarker?.map = nil
                    let marker = GMSMarker(position: coordinate)
                    marker.icon = UIImage(named: "greenGPS")
                    marker.map = self.mapView
                    self.toMarker = marker
                }
                
                self.moveCamera(to: coordinate, zoom: 18)
                self.activeTextField = nil
            }
        }
    }
    
    @IBAction func btnDirection(_ sender: UIButton) {
        guard let origin = fromLocation, let destination = toLocation else {
            print("Origin or destination location is nil. Cannot draw directions.")
            return
        }
        
        // Clear any existing polyline before drawing a new one
        self.polyline?.map = nil
        
        let originString = "\(origin.latitude),\(origin.longitude)"
        let destinationString = "\(destination.latitude),\(destination.longitude)"
        let apikey = "AIzaSyCKsLPlGdnoV_pGe3BrrTqd3oxqlhKBUJc"
        
        let directionURL = "https://maps.googleapis.com/maps/api/directions/json?origin=\(originString)&destination=\(destinationString)&key=\(apikey)"
        
        guard let url = URL(string: directionURL) else {
            print("Invalid URL")
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }
            if let error = error {
                print("Direction API error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else {
                print("No data received from directions API")
                return
            }
            
            do {
                guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    print("Failed to cast JSON to dictionary")
                    return
                }
                
                print("Full JSON Response: \(json)")
                
                guard
                    let status = json["status"] as? String, status == "OK",
                    let routes = json["routes"] as? [[String: Any]],
                    let route = routes.first,
                    let overviewPolyline = route["overview_polyline"] as? [String: Any],
                    let points = overviewPolyline["points"] as? String
                else {
                    let status = json["status"] as? String ?? "N/A"
                    let errorMessage = json["error_message"] as? String ?? "N/A"
                    print("Failed to parse directions JSON. Status: \(status), Error: \(errorMessage)")
                    return
                }
                
                DispatchQueue.main.async {
                    self.drawPath(from: points)
                    
                    // Fit the map to the new route
                    if let path = GMSPath(fromEncodedPath: points) {
                        let bounds = GMSCoordinateBounds(path: path)
                        let cameraUpdate = GMSCameraUpdate.fit(bounds, withPadding: 50.0)
                        self.mapView.animate(with: cameraUpdate)
                    }
                }
                
            } catch {
                print("JSON parse error: \(error.localizedDescription)")
            }
            
        }.resume()
    }
    
    private func drawPath(from polyStr: String) {
        let path = GMSPath(fromEncodedPath: polyStr)
        self.polyline = GMSPolyline(path: path)
        self.polyline?.strokeWidth = 5.0
        self.polyline?.strokeColor = .systemBlue
        self.polyline?.map = mapView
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
        // Only set `fromLocation` the first time to avoid it updating constantly.
        if fromLocation == nil {
            fromLocation = coordinate
            moveCamera(to: coordinate, zoom: 18)
            reverseGeocode(coordinate, into: txtFrom)
            
            // Add a red marker for the starting location
            fromMarker?.map = nil
            let marker = GMSMarker(position: coordinate)
            marker.icon = UIImage(named: "redGPS")
            marker.map = mapView
            fromMarker = marker
        }
        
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
        
        // You should check if the view controller is already being presented to avoid crashes
        if presentedViewController == nil {
            present(autocompleteController, animated: true, completion: nil)
        }
        
        return false
    }
}

extension locationManagerViewController: GMSAutocompleteViewControllerDelegate {
    func viewController(_ viewController: GMSAutocompleteViewController, didAutocompleteWith place: GMSPlace) {
        dismiss(animated: true) {
            // Dismiss the controller first, then update the UI
            DispatchQueue.main.async {
                guard let activeTextField = self.activeTextField else { return }
                
                activeTextField.text = place.formattedAddress
                
                let marker = GMSMarker(position: place.coordinate)
                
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
                
                self.moveCamera(to: place.coordinate, zoom: 18)
                
                self.activeTextField = nil
            }
        }
    }
    
    func viewController(_ viewController: GMSAutocompleteViewController, didFailAutocompleteWithError error: Error) {
        print("Autocomplete Error: \(error.localizedDescription)")
        dismiss(animated: true, completion: nil)
    }
    
    func wasCancelled(_ viewController: GMSAutocompleteViewController) {
        dismiss(animated: true, completion: nil)
    }
}

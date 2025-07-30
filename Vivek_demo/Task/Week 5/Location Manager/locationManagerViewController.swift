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

class locationManagerViewController: UIViewController {

    @IBOutlet weak var txtFrom: UITextField!
    @IBOutlet weak var txtTo: UITextField!
    @IBOutlet weak var mapLocateView: UIView!

    @MainActor private var fromLocation: CLLocationCoordinate2D?
    @MainActor private var toLocation: CLLocationCoordinate2D?
    @MainActor private var activeTextField: UITextField?
    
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
//        reverseGeocode(coordinate, into: txtFrom)
        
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
            
            if activeTextField == self.txtFrom {
                self.fromLocation = place.coordinate
            } else if activeTextField == self.txtTo {
                self.toLocation = place.coordinate
            }
            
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

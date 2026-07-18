import Foundation
import CoreLocation
import Combine

// Colombo, Sri Lanka default fallback coordinates
private let colomboLatitude: Double = 6.9271
private let colomboLongitude: Double = 79.8612

class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var currentLocation: CLLocationCoordinate2D?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let manager = CLLocationManager()
    private var hasRequested = false

    /// Returns actual GPS fix, or Colombo as fallback — never returns nil / 0,0
    var bestAvailableLocation: CLLocationCoordinate2D {
        if let loc = manager.location?.coordinate,
           abs(loc.latitude) > 0.001 || abs(loc.longitude) > 0.001 {
            return loc
        }
        return CLLocationCoordinate2D(latitude: colomboLatitude, longitude: colomboLongitude)
    }

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest

        let status = CLLocationManager.authorizationStatus()
        self.authorizationStatus = status
        print("📍 LocationService initialized — status: \(status.rawValue)")

        // Start immediately if permission already granted
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }

    func requestPermission() {
        guard CLLocationManager.locationServicesEnabled() else {
            print("❌ Location services disabled")
            return
        }

        let status = CLLocationManager.authorizationStatus()
        print("📍 Status: \(status.rawValue)")

        if status == .notDetermined && !hasRequested {
            hasRequested = true
            print("📍 Requesting permission...")
            manager.requestWhenInUseAuthorization()
        } else if status == .denied || status == .restricted {
            print("❌ Permission denied — using Colombo fallback")
        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
            print("✅ Already authorized")
            manager.startUpdatingLocation()
        }
    }

    /// Legacy getter — prefer bestAvailableLocation so we never get 0,0
    func getLocation() -> CLLocationCoordinate2D? {
        return manager.location?.coordinate
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        currentLocation = locations.last?.coordinate
        print("📍 Location: \(String(describing: currentLocation))")
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("⚠️ Location error: \(error)")
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        authorizationStatus = status
        print("📍 Status changed: \(status.rawValue)")

        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            print("✅ LOCATION AUTHORIZED!")
            manager.startUpdatingLocation()
        case .denied, .restricted:
            print("❌ Location denied — Colombo fallback active")
        case .notDetermined:
            print("⏳ Still not determined")
        @unknown default:
            break
        }
    }
}

extension CLLocationCoordinate2D: Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        return lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}


import Foundation
import CoreLocation
import Combine

class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var currentLocation: CLLocationCoordinate2D?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    private let manager = CLLocationManager()
    private var hasRequested = false
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        
        self.authorizationStatus = CLLocationManager.authorizationStatus()
        print("📍 LocationService initialized")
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
            print("❌ Permission denied")
        } else if status == .authorizedWhenInUse || status == .authorizedAlways {
            print("✅ Already authorized")
            manager.startUpdatingLocation()
        }
    }
    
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
            print("❌ Location denied!")
        case .notDetermined:
            print("⏳ Still not determined")
            
            break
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

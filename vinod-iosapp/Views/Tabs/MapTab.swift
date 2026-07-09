import SwiftUI
import MapKit
import Combine

struct MapTab: View {

    @StateObject private var statsVM = StatsVM()
    @StateObject private var locationService = LocationService()

    // Default position ekak denawa initial state ekata
    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        NavigationStack {
            Map(position: $cameraPosition) {
                UserAnnotation()

                ForEach(statsVM.sessions) { session in
                    Marker(
                        "Score: \(session.score)",
                        coordinate: CLLocationCoordinate2D(
                            latitude: session.latitude,
                            longitude: session.longitude
                        )
                    )
                }
            }
            .navigationTitle("Map")
            // Aluth SwiftUI MapKit eke user controls penvanna meka danna puluwan
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }
            .onAppear {
                locationService.requestPermission()
            }
            // locationService eke currentLocation change weddi camera position eka update karanna safe kramayak
            .onChange(of: locationService.currentLocation) { oldValue, newValue in
                if let newValue = newValue {
                    cameraPosition = .region(
                        MKCoordinateRegion(
                            center: newValue,
                            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                        )
                    )
                }
            }
            .overlay {
                if statsVM.sessions.isEmpty {
                    Text("No games played yet!\nPlay a game to see it on the map")
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                }
            }
        }
    }
}

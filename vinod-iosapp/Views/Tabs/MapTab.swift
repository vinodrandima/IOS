import SwiftUI
import MapKit
import Combine

struct MapTab: View {

    @StateObject private var statsVM = StatsVM()
    @StateObject private var locationService = LocationService()

    // Default to Colombo, Sri Lanka — updates to real GPS when permission granted
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 6.9271, longitude: 79.8612),
            span: MKCoordinateSpan(latitudeDelta: 0.15, longitudeDelta: 0.15)
        )
    )
    
    // Bottom drawer expand/collapse state
    @State private var isDrawerExpanded: Bool = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // Map component showing markers for each recorded session
                Map(position: $cameraPosition) {
                    UserAnnotation()

                    ForEach(statsVM.sessions) { session in
                        Marker(
                            "\(session.mode.rawValue): \(session.score)",
                            coordinate: CLLocationCoordinate2D(
                                latitude: session.latitude,
                                longitude: session.longitude
                            )
                        )
                        .tint(markerColor(for: session.mode))
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                }
                
                // Expandable history list drawer overlay with liquid glass styling
                if !statsVM.sessions.isEmpty {
                    historyDrawer
                } else {
                    noGamesOverlay
                }
            }
            .navigationTitle("Map History")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                statsVM.loadSessions()
                locationService.requestPermission()
            }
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
        }
    }
    
    // Fallback UI when history is empty
    private var noGamesOverlay: some View {
        Text("No games played yet!\nPlay a game to see it on the map")
            .multilineTextAlignment(.center)
            .font(.subheadline)
            .foregroundColor(.primary)
            .padding()
            .glassmorphic(cornerRadius: 16)
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
    }
    
    // Glassmorphic sliding history drawer
    private var historyDrawer: some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    isDrawerExpanded.toggle()
                }
            }) {
                VStack(spacing: 4) {
                    // Drawer Indicator
                    Capsule()
                        .fill(Color.secondary.opacity(0.4))
                        .frame(width: 36, height: 5)
                        .padding(.top, 8)
                    
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundColor(.blue)
                        
                        Text("Game History")
                            .font(.system(.headline, design: .rounded))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text("\(statsVM.sessions.count) games")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.primary.opacity(0.05))
                            .cornerRadius(8)
                        
                        Image(systemName: isDrawerExpanded ? "chevron.down" : "chevron.up")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            if isDrawerExpanded {
                Divider()
                    .background(Color.white.opacity(0.15))
                
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(statsVM.sessions.reversed()) { session in
                            Button(action: {
                                zoomTo(session)
                            }) {
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(markerColor(for: session.mode).opacity(0.2))
                                            .frame(width: 40, height: 40)
                                        
                                        Image(systemName: iconFor(session.mode))
                                            .foregroundColor(markerColor(for: session.mode))
                                            .font(.headline)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(session.mode.rawValue)
                                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                                            .foregroundColor(.primary)
                                        
                                        Text(formatDate(session.timestamp))
                                            .font(.system(size: 11))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("Score")
                                            .font(.system(size: 10))
                                            .foregroundColor(.secondary)
                                        Text("\(session.score)")
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundColor(.primary)
                                    }
                                    
                                    Image(systemName: "location.magnifyingglass")
                                        .font(.system(size: 14))
                                        .foregroundColor(.blue)
                                        .padding(.leading, 4)
                                }
                                .padding(.all, 10)
                                .background(Color.primary.opacity(0.03))
                                .cornerRadius(12)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.all, 12)
                }
                .frame(maxHeight: 260)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .glassmorphic(cornerRadius: 22)
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
    }
    
    // Zoom and center camera onto the selected history session
    private func zoomTo(_ session: GameSession) {
        withAnimation(.easeInOut(duration: 1.0)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: session.latitude, longitude: session.longitude),
                    span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
                )
            )
        }
        withAnimation(.spring(response: 0.4)) {
            isDrawerExpanded = false
        }
    }
    
    // Helper colors
    private func markerColor(for mode: GameMode) -> Color {
        switch mode {
        case .quiz: return .blue
        case .tap: return .orange
        case .light: return .purple
        }
    }
    
    // Helper icons
    private func iconFor(_ mode: GameMode) -> String {
        switch mode {
        case .quiz: return "brain.head.profile"
        case .tap: return "hand.tap.fill"
        case .light: return "lightbulb.fill"
        }
    }
    
    // Helper date formatting
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}


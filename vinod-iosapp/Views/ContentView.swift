import SwiftUI

struct ContentView: View {
    @StateObject private var locationService = LocationService()
    @State private var selectedTab = 0
    @AppStorage("appTheme") private var appTheme = "System"
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeTab()
                .tag(0)
                .tabItem {
                    Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
                }
            
            StatsTab()
                .tag(1)
                .tabItem {
                    Label("Stats", systemImage: selectedTab == 1 ? "chart.bar.fill" : "chart.bar")
                }
            
            MapTab()
                .tag(2)
                .tabItem {
                    Label("Map", systemImage: selectedTab == 2 ? "map.fill" : "map")
                }
            
            SettingsTab()
                .tag(3)
                .tabItem {
                    Label("Settings", systemImage: selectedTab == 3 ? "gearshape.fill" : "gearshape")
                }
        }
        .tint(.purple)
        .preferredColorScheme(appTheme == "Light" ? .light : (appTheme == "Dark" ? .dark : nil))
        .onAppear {
            print("📱 Native UI Loaded")
            // Location permissions standard විදිහට request කිරීම
            locationService.requestPermission()
        }
    }
}

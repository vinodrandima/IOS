import SwiftUI
import CoreLocation

struct TapFrenzyView: View {
    @StateObject private var viewModel = TapFrenzyVM()
    @StateObject private var statsVM = StatsVM()
    @StateObject private var locationService = LocationService()
    @Environment(\.dismiss) private var dismiss
    
    private let maxCircleSize: CGFloat = 300
    
    
    private var timePercentage: CGFloat {
        let totalTime: CGFloat = 10.0
        let remaining = CGFloat(viewModel.timeRemaining)
        return max(0, min(1, remaining / totalTime))
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 10) {
                Text("Time: \(viewModel.timeRemaining)s")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Button(action: {
                    viewModel.handleTap()
                }) {
                    Circle()
                        .fill(viewModel.gameActive ? Color.red : Color.gray.opacity(0.3))
                        .frame(
                            width: viewModel.gameActive ? maxCircleSize * timePercentage : maxCircleSize,
                            height: viewModel.gameActive ? maxCircleSize * timePercentage : maxCircleSize
                        )
                        .animation(.linear(duration: 0.2), value: viewModel.timeRemaining)
                        .overlay(
                            Text(viewModel.gameActive ? "Hit Me" : "Game Over")
                                .font(.title)
                                .foregroundColor(viewModel.gameActive ? .yellow : .secondary)
                                .bold()
                        )
                }
                .frame(width: maxCircleSize, height: maxCircleSize)
                
                Text("Score: \(viewModel.score)")
                    .font(.title)
                    .bold()
                
                Button(viewModel.gameActive ? "Playing" : "Start Game") {
                    viewModel.startGame()
                }
                .disabled(viewModel.gameActive)
                .buttonStyle(.borderedProminent)
                
                Button("Home") {
                    dismiss()
                }
                .padding(.top)
            }
            .padding()
            .navigationTitle("Tap Frenzy")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            locationService.requestPermission()
        }
        
        .onChange(of: viewModel.gameActive) {
            if !viewModel.gameActive && viewModel.timeRemaining == 0 {
                saveGameResult()
            }
        }
    }
    
    func saveGameResult() {
        let location = locationService.getLocation()
        let latitude = location?.latitude ?? 0.0
        let longitude = location?.longitude ?? 0.0
        
        print("📍 Location: \(String(describing: location))")
        
        let session = GameSession(
            mode: .tap,
            score: viewModel.score,
            timestamp: Date(),
            latitude: latitude,
            longitude: longitude
        )
        statsVM.saveSession(session)
        print("✅ Saved Tap Frenzy Score: \(viewModel.score)")
    }
}

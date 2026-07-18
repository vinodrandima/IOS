import SwiftUI
import CoreLocation

struct TapFrenzyView: View {
    @StateObject private var viewModel = TapFrenzyVM()
    @StateObject private var statsVM = StatsVM()
    @StateObject private var locationService = LocationService()
    @Environment(\.dismiss) private var dismiss
    
    // Decreased the target size for a smaller circle
    private let maxCircleSize: CGFloat = 110
    
    // Track play area coordinate boundaries
    @State private var circlePosition = CGPoint.zero
    @State private var playAreaSize = CGSize.zero
    
    private var timePercentage: CGFloat {
        let totalTime: CGFloat = 10.0
        let remaining = CGFloat(viewModel.timeRemaining)
        return max(0, min(1, remaining / totalTime))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Glassmorphism background
                GlassBackgroundView()
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Header stats card
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("TIME REMAINING")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.secondary)
                            Text("\(viewModel.timeRemaining)s")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("CURRENT SCORE")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.secondary)
                            Text("\(viewModel.score)")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.purple)
                        }
                    }
                    .padding()
                    .glassmorphic(cornerRadius: 16)
                    .padding(.horizontal)
                    
                    // Main Play Field Area
                    ZStack {
                        // Bordered Glass Panel for Play Area
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white.opacity(0.02))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(
                                        LinearGradient(
                                            colors: [.white.opacity(0.2), .white.opacity(0.05)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1.5
                                    )
                            )
                            .shadow(color: Color.black.opacity(0.05), radius: 10)
                        
                        if viewModel.gameActive {
                            // Target circle jumping around randomly
                            Button(action: {
                                viewModel.handleTap()
                                moveCircleRandomly()
                            }) {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.purple, .pink],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(
                                        width: max(30, maxCircleSize * timePercentage),
                                        height: max(30, maxCircleSize * timePercentage)
                                    )
                                    .shadow(color: .purple.opacity(0.4), radius: 10, y: 4)
                                    .overlay(
                                        Text("TAP!")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                            }
                            .position(circlePosition)
                            .transition(.scale)
                        } else {
                            // Game Over or Welcome overlay
                            VStack(spacing: 20) {
                                Image(systemName: "hand.tap")
                                    .font(.system(size: 50))
                                    .foregroundColor(.purple)
                                
                                Text(viewModel.score > 0 ? "Game Over" : "Tap Frenzy")
                                    .font(.system(.title, design: .rounded))
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                
                                if viewModel.score > 0 {
                                    Text("Final Score: \(viewModel.score)")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.secondary)
                                }
                                
                                Button(action: {
                                    viewModel.startGame()
                                    // Center circle initially when game starts
                                    circlePosition = CGPoint(x: playAreaSize.width / 2, y: playAreaSize.height / 2)
                                }) {
                                    Text(viewModel.score > 0 ? "Play Again" : "Start Game")
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 32)
                                        .padding(.vertical, 14)
                                        .background(Color.purple)
                                        .cornerRadius(12)
                                        .shadow(color: .purple.opacity(0.3), radius: 8)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(
                        GeometryReader { geo in
                            Color.clear
                                .onAppear {
                                    playAreaSize = geo.size
                                    circlePosition = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                                }
                                .onChange(of: geo.size) { oldValue, newValue in
                                    playAreaSize = newValue
                                    circlePosition = CGPoint(x: newValue.width / 2, y: newValue.height / 2)
                                }
                        }
                    )
                    .padding(.horizontal)
                    
                    Button("Home") {
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .padding(.bottom, 10)
                }
                .padding(.vertical)
            }
            .navigationTitle("Tap Frenzy")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            locationService.requestPermission()
        }
        .onChange(of: viewModel.gameActive) { oldValue, newValue in
            // Save results on game over
            if !newValue && viewModel.timeRemaining == 0 {
                saveGameResult()
            }
            // Reset position on state change
            withAnimation(.spring()) {
                circlePosition = CGPoint(x: playAreaSize.width / 2, y: playAreaSize.height / 2)
            }
        }
    }
    
    // Jump circle to random coordinates within container bounds
    private func moveCircleRandomly() {
        let padding: CGFloat = maxCircleSize / 2 + 10
        let maxX = max(padding, playAreaSize.width - padding)
        let maxY = max(padding, playAreaSize.height - padding)
        
        let randomX = CGFloat.random(in: padding...maxX)
        let randomY = CGFloat.random(in: padding...maxY)
        
        withAnimation(.spring(response: 0.28, dampingFraction: 0.65)) {
            circlePosition = CGPoint(x: randomX, y: randomY)
        }
    }
    
    func saveGameResult() {
        let location = locationService.bestAvailableLocation
        let session = GameSession(
            mode: .tap,
            score: viewModel.score,
            timestamp: Date(),
            latitude: location.latitude,
            longitude: location.longitude
        )
        statsVM.saveSession(session)
        print("✅ Saved Tap Frenzy Score: \(viewModel.score) @ (\(location.latitude), \(location.longitude))")
    }
}

import SwiftUI
import CoreLocation

struct LightItUpView: View {
    @StateObject private var viewModel = LightItUpVM()
    @StateObject private var statsVM = StatsVM()
    @StateObject private var locationService = LocationService()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                GlassBackgroundView()
                    .ignoresSafeArea()
                
                VStack {
                    if !viewModel.isRunning && !viewModel.gameOver {
                        welcomeView
                    } else if viewModel.gameOver {
                        gameOverView
                    } else {
                        gameView
                    }
                }
            }
            .navigationTitle("Light It Up")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            locationService.requestPermission()
        }
        .onChange(of: viewModel.gameOver) { oldValue, newValue in
            if newValue {
                saveGameResult()
            }
        }
    }
    
    // MARK: - Welcome View
    private var welcomeView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 70))
                .foregroundColor(.yellow)
            
            VStack(spacing: 8) {
                Text("Light It Up")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Tap the lights before they fade away!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Text("High Score: \(viewModel.highScore)")
                .font(.headline)
            
            Spacer()
            
            Button(action: { viewModel.startGame() }) {
                Text("Start Game")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .cornerRadius(10)
                    .shadow(color: .purple.opacity(0.3), radius: 8)
            }
            .padding(.horizontal)
        }
        .padding()
    }
    
    // MARK: - Game View
    private var gameView: some View {
        VStack(spacing: 20) {
            // Stats Header
            HStack {
                Text("Score: \(viewModel.score)")
                Spacer()
                Text("Level: L\(viewModel.currentLevel.rawValue)")
                Spacer()
                Text("Time: \(viewModel.timeRemaining)s")
            }
            .font(.headline)
            .padding(.horizontal)
            
            // Lives Tracker
            HStack {
                ForEach(0..<viewModel.maxLives, id: \.self) { index in
                    Image(systemName: index < viewModel.lives ? "heart.fill" : "heart")
                        .foregroundColor(.red)
                }
                Spacer()
            }
            .padding(.horizontal)
            
            Spacer()
            
            // Grid Components
            let sideCount = Int(sqrt(Double(viewModel.cards.count)))
            let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: sideCount)
            
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(viewModel.cards.indices, id: \.self) { index in
                    let isLit = viewModel.cards[index].isLit
                    let glowColor = viewModel.currentLevel.glowColor
                    
                    ZStack {
                        if isLit {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(glowColor)
                                .shadow(color: glowColor.opacity(0.8), radius: 10)
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.04))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                                )
                                .overlay(
                                    BombView()
                                )
                        }
                    }
                    .frame(height: cardSize(for: viewModel.cards.count))
                    .onTapGesture {
                        viewModel.handleCardTap(index: index)
                    }
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding(.vertical)
    }
    
    // MARK: - Game Over View
    private var gameOverView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("Game Over")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(spacing: 8) {
                Text("Your Score")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("\(viewModel.score)")
                    .font(.system(size: 50, weight: .heavy))
                    .foregroundColor(.purple)
            }
            
            Spacer()
            
            Button(action: { viewModel.resetGame() }) {
                Text("Play Again")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .cornerRadius(10)
                    .shadow(color: .purple.opacity(0.3), radius: 8)
            }
            .padding(.horizontal)
        }
        .padding()
    }
    
    // MARK: - Helper
    private func cardSize(for count: Int) -> CGFloat {
        switch count {
        case 3: return 100
        case 4: return 85
        case 6: return 75
        case 9: return 65
        default: return 80
        }
    }
    
    private func saveGameResult() {
        let location = locationService.bestAvailableLocation
        let session = GameSession(
            mode: .light,
            score: viewModel.score,
            timestamp: Date(),
            latitude: location.latitude,
            longitude: location.longitude
        )
        statsVM.saveSession(session)
        print("✅ Saved Light It Up Score: \(viewModel.score) @ (\(location.latitude), \(location.longitude))")
    }
}

struct BombView: View {
    @State private var isPulsing = false
    
    var body: some View {
        ZStack {
            // Fuse line
            Path { path in
                path.move(to: CGPoint(x: 12, y: 12))
                path.addQuadCurve(to: CGPoint(x: 20, y: 2), control: CGPoint(x: 18, y: 9))
            }
            .stroke(Color.orange, lineWidth: 2)
            
            // Fuse Spark
            Circle()
                .fill(Color.red)
                .frame(width: 5, height: 5)
                .shadow(color: .yellow, radius: 3)
                .offset(x: 8, y: -13)
            
            // Bomb Cap
            RoundedRectangle(cornerRadius: 1)
                .fill(Color.primary.opacity(0.85))
                .frame(width: 8, height: 4)
                .offset(x: -3, y: -12)
            
            // Bomb body
            Circle()
                .fill(Color.primary.opacity(0.85))
                .frame(width: 24, height: 24)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        .padding(2)
                )
                .offset(x: -3, y: 0)
        }
        .scaleEffect(isPulsing ? 1.08 : 0.92)
        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isPulsing)
        .onAppear {
            isPulsing = true
        }
    }
}

#Preview {
    LightItUpView()
}

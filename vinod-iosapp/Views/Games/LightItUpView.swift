import SwiftUI

struct LightItUpView: View {
    @StateObject private var viewModel = LightItUpVM()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                if !viewModel.isRunning && !viewModel.gameOver {
                    welcomeView
                } else if viewModel.gameOver {
                    gameOverView
                } else {
                    gameView
                }
            }
            .navigationTitle("Light It Up")
            .navigationBarTitleDisplayMode(.inline)
//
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
                    .background(Color.blue)
                    .cornerRadius(10)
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
                    RoundedRectangle(cornerRadius: 10)
                        .fill(viewModel.cards[index].isLit ? Color.yellow : Color(.systemGray4))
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
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            Button(action: { viewModel.resetGame() }) {
                Text("Play Again")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(10)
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
}

#Preview {
    LightItUpView()
}

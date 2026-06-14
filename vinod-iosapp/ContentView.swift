import SwiftUI
import Combine

struct ContentView: View {
    // --- GAME STATE ---
    @State private var score = 0
    @State private var timeRemaining = 10.0 // Using Double for smooth UI updates
    @State private var isGameOver = false
    @State private var highScore = UserDefaults.standard.integer(forKey: "HighScore")
    
    // Challenge 3 State: Moving Target
    @State private var buttonPosition = CGPoint(x: 0.5, y: 0.5) // Normalized coordinates (0.0 to 1.0)
    
    // --- TIMER SYSTEM ---
    // FIXED: Corrected syntax chain by removing semicolons and standalone function call syntax
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // Background Color
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if !isGameOver {
                // ==================== GAME SCREEN ====================
                VStack(spacing: 30) {
                    // Header Area (Score & Timer)
                    HStack {
                        VStack(alignment: .leading) {
                            Text("SCORE")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            Text("\(score)")
                                .font(.system(.largeTitle, design: .rounded))
                                .fontWeight(.black)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            Text("TIME")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            Text(String(format: "%.1fs", timeRemaining))
                                .font(.system(.largeTitle, design: .rounded))
                                .fontWeight(.black)
                                .foregroundColor(timeRemaining <= 3 ? .red : .primary)
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 20)
                    
                    // High Score Badge
                    Text("🏆 High Score: \(highScore)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(20)
                    
                    // Core Gameplay Area (GeometryReader allows coordinates for the moving button)
                    GeometryReader { geometry in
                        Button(action: {
                            self.handleTap()
                        }) {
                            Text("TAP!")
                                .font(.title)
                                .fontWeight(.black)
                                .foregroundColor(.white)
                                .frame(width: buttonSize, height: buttonSize)
                                .background(Color.blue)
                                .clipShape(Circle())
                                .shadow(color: .blue.opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                        // Challenge 3: Position the button randomly within the safe bounds
                        .position(
                            x: buttonPosition.x * (geometry.size.width - buttonSize) + (buttonSize / 2),
                            y: buttonPosition.y * (geometry.size.height - buttonSize) + (buttonSize / 2)
                        )
                    }
                    .padding()
                }
            } else {
                // ==================== GAME OVER SCREEN ====================
                VStack(spacing: 25) {
                    Spacer()
                    
                    Text("⏰ TIME'S UP!")
                        .font(.system(.largeTitle, design: .rounded))
                        .fontWeight(.black)
                        .foregroundColor(.red)
                    
                    VStack(spacing: 8) {
                        Text("FINAL SCORE")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.secondary)
                        Text("\(score)")
                            .font(.system(size: 70, weight: .black, design: .rounded))
                    }
                    
                    if score > highScore && score > 0 {
                        Text("🎉 NEW HIGH SCORE! 🎉")
                            .font(.headline)
                            .foregroundColor(.green)
                            .padding(.bottom, 10)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        self.resetGame()
                    }) {
                        Text("Play Again")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(15)
                            .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
                }
                .transition(.opacity)
            }
        }
        // --- TICK LOGIC ---
        .onReceive(timer) { _ in
            guard !isGameOver else { return }
            
            if timeRemaining > 0.1 {
                timeRemaining -= 0.1
                
                // Challenge 3: Move target every 2 seconds
                let ticksRemaining = Int((timeRemaining * 10).rounded())
                if ticksRemaining % 20 == 0 {
                    moveTarget()
                }
            } else {
                endGame()
            }
        }
    }
    
    // --- GAME ACTIONS ---
    
    private func handleTap() {
        score += 1
    }
    
    private func endGame() {
        timeRemaining = 0
        isGameOver = true
        
        // Save High Score
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(score, forKey: "HighScore")
        }
    }
    
    private func resetGame() {
        withAnimation {
            score = 0
            timeRemaining = 10.0
            buttonPosition = CGPoint(x: 0.5, y: 0.5)
            isGameOver = false
        }
    }
    
    // --- CHALLENGE MECHANICS ---
    
    // Challenge 3: Move target randomly with a smooth animation spring
    private func moveTarget() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            buttonPosition = CGPoint(
                x: Double.random(in: 0.0...1.0),
                y: Double.random(in: 0.0...1.0)
            )
        }
    }
    
    // Challenge 4: Shrinking Button dynamic computation
    private var buttonSize: CGFloat {
        let baseSize: CGFloat = 140
        let minSize: CGFloat = 60
        let progress = CGFloat(timeRemaining / 10.0) // 1.0 down to 0.0
        
        return minSize + (baseSize - minSize) * progress
    }
}
#Preview {
    ContentView()
}

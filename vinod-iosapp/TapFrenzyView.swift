import SwiftUI
import Combine

struct TapFrenzyView: View {
    @State private var score = 0
    @State private var timeRemaining = 10.0
    @State private var isGameOver = false
    @AppStorage("TapFrenzyHighScore") private var highScore = 0
    @State private var buttonPosition = CGPoint(x: 0.5, y: 0.5)
    
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if !isGameOver {
                VStack(spacing: 30) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("SCORE").font(.caption).fontWeight(.bold).foregroundColor(.secondary)
                            Text("\(score)").font(.system(.largeTitle, design: .rounded)).fontWeight(.black)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("TIME").font(.caption).fontWeight(.bold).foregroundColor(.secondary)
                            Text(String(format: "%.1fs", timeRemaining))
                                .font(.system(.largeTitle, design: .rounded))
                                .fontWeight(.black)
                                .foregroundColor(timeRemaining <= 3 ? .red : .primary)
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    Text("🏆 High Score: \(highScore)")
                        .font(.subheadline).fontWeight(.semibold).foregroundColor(.orange)
                        .padding(.vertical, 6).padding(.horizontal, 12)
                        .background(Color.orange.opacity(0.1)).cornerRadius(20)
                    
                    GeometryReader { geometry in
                        Button(action: { self.handleTap() }) {
                            Text("TAP!")
                                .font(.title).fontWeight(.black).foregroundColor(.white)
                                .frame(width: buttonSize, height: buttonSize)
                                .background(Color.blue).clipShape(Circle())
                                .shadow(color: .blue.opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                        .position(
                            x: buttonPosition.x * (geometry.size.width - buttonSize) + (buttonSize / 2),
                            y: buttonPosition.y * (geometry.size.height - buttonSize) + (buttonSize / 2)
                        )
                    }
                    .padding()
                }
            } else {
                VStack(spacing: 25) {
                    Spacer()
                    Text("⏰ TIME'S UP!").font(.system(.largeTitle, design: .rounded)).fontWeight(.black).foregroundColor(.red)
                    VStack(spacing: 8) {
                        Text("FINAL SCORE").font(.subheadline).fontWeight(.bold).foregroundColor(.secondary)
                        Text("\(score)").font(.system(size: 70, weight: .black, design: .rounded))
                    }
                    if score > highScore && score > 0 {
                        Text("🎉 NEW HIGH SCORE! 🎉").font(.headline).foregroundColor(.green)
                    }
                    Spacer()
                    Button(action: { self.resetGame() }) {
                        Text("Play Again").font(.headline).fontWeight(.bold).foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding().background(Color.green).cornerRadius(15)
                    }
                    .padding(.horizontal, 40).padding(.bottom, 40)
                }
            }
        }
        .navigationTitle("Tap Frenzy")
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(timer) { _ in
            guard !isGameOver else { return }
            if timeRemaining > 0.1 {
                timeRemaining -= 0.1
                let ticksRemaining = Int((timeRemaining * 10).rounded())
                if ticksRemaining % 20 == 0 { moveTarget() }
            } else { endGame() }
        }
    }
    
    private func handleTap() { score += 1 }
    private func moveTarget() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            buttonPosition = CGPoint(x: Double.random(in: 0.0...1.0), y: Double.random(in: 0.0...1.0))
        }
    }
    private func endGame() {
        timeRemaining = 0
        isGameOver = true
        if score > highScore { highScore = score }
    }
    private func resetGame() {
        score = 0
        timeRemaining = 10.0
        buttonPosition = CGPoint(x: 0.5, y: 0.5)
        isGameOver = false
    }
    private var buttonSize: CGFloat {
        let baseSize: CGFloat = 140
        let minSize: CGFloat = 60
        let progress = CGFloat(timeRemaining / 10.0)
        return minSize + (baseSize - minSize) * progress
    }
}

import SwiftUI
import Combine

// --- Models & Configuration Support structures ---
struct Card: Identifiable {
    let id: Int
    var isLit: Bool = false
}

enum GameLevel: String {
    case l1 = "Level 1"
    case l2 = "Level 2"
    case l3 = "Level 3"
    case l4 = "Level 4"
    
    var gridColumns: Int {
        switch self {
        case .l1: return 3
        case .l2: return 2
        case .l3: return 3
        case .l4: return 3
        }
    }
    
    var totalCards: Int {
        switch self {
        case .l1: return 3
        case .l2: return 4
        case .l3: return 6
        case .l4: return 9
        }
    }
    
    var litDuration: Double {
        switch self {
        case .l1: return 1.5
        case .l2: return 1.2
        case .l3: return 1.0
        case .l4: return 0.8
        }
    }
    
    var glowColor: Color {
        switch self {
        case .l1: return .green
        case .l2: return .blue
        case .l3: return .purple
        case .l4: return .red
        }
    }
}

struct LightItUpView: View {
    @State private var score = 0
    @State private var timeElapsed = 0.0
    @State private var isGameOver = false
    @AppStorage("LightItUpHighScore") private var highScore = 0
    
    @State private var cards: [Card] = []
    @State private var currentLevel: GameLevel = .l1
    @State private var lastTickTime: Double = 0.0
    
    let gameTimer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if !isGameOver {
                VStack(spacing: 20) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("SCORE").font(.caption).fontWeight(.bold).foregroundColor(.secondary)
                            Text("\(score)").font(.system(.title, design: .rounded)).fontWeight(.black)
                        }
                        Spacer()
                        
                        Text(currentLevel.rawValue)
                            .font(.headline).fontWeight(.bold).foregroundColor(.white)
                            .padding(.vertical, 6).padding(.horizontal, 16)
                            .background(currentLevel.glowColor)
                            .cornerRadius(10)
                        
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("TIME LEFT").font(.caption).fontWeight(.bold).foregroundColor(.secondary)
                            Text(String(format: "%.1fs", max(60.0 - timeElapsed, 0)))
                                .font(.system(.title, design: .rounded)).fontWeight(.black)
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.top, 10)
                    
                    Text("🏆 Mode Best: \(highScore)")
                        .font(.caption).fontWeight(.bold).foregroundColor(.orange)
                    
                    Spacer()
                    
                    let columns = Array(repeating: GridItem(.flexible(), spacing: 15), count: currentLevel.gridColumns)
                    
                    LazyVGrid(columns: columns, spacing: 15) {
                        ForEach(cards) { card in
                            Rectangle()
                                .fill(card.isLit ? currentLevel.glowColor : Color(.secondarySystemGroupedBackground))
                                .frame(height: 100)
                                .cornerRadius(12)
                                .shadow(color: card.isLit ? currentLevel.glowColor.opacity(0.5) : Color.clear, radius: 10)
                                .scaleEffect(card.isLit ? 1.05 : 1.0)
                                .overlay(Text(card.isLit ? "💡" : "").font(.largeTitle))
                                .onTapGesture { handleCardTap(card: card) }
                        }
                    }
                    .padding(25)
                    .id(currentLevel)
                    
                    Spacer()
                }
            } else {
                VStack(spacing: 25) {
                    Spacer()
                    Text("⏰ 60s ROUND OVER!").font(.system(.largeTitle, design: .rounded)).fontWeight(.black).foregroundColor(.red)
                    VStack(spacing: 8) {
                        Text("FINAL SCORE").font(.subheadline).fontWeight(.bold).foregroundColor(.secondary)
                        Text("\(score)").font(.system(size: 70, weight: .black, design: .rounded))
                    }
                    if score > highScore && score > 0 {
                        Text("🎉 NEW MODE HIGH SCORE! 🎉").font(.headline).foregroundColor(.green)
                    }
                    Spacer()
                    Button(action: { self.startNewGame() }) {
                        Text("Play Again").font(.headline).fontWeight(.bold).foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding().background(Color.purple).cornerRadius(15)
                    }
                    .padding(.horizontal, 40).padding(.bottom, 40)
                }
            }
        }
        .navigationTitle("Light It Up")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { startNewGame() }
        .onReceive(gameTimer) { _ in
            guard !isGameOver else { return }
            timeElapsed += 0.1
            updateLevelBasedOnTime()
            if timeElapsed - lastTickTime >= currentLevel.litDuration { triggerNextTick() }
            if timeElapsed >= 60.0 { endGame() }
        }
    }
    
    private func startNewGame() {
        score = 0
        timeElapsed = 0.0
        lastTickTime = 0.0
        currentLevel = .l1
        isGameOver = false
        setupGrid()
        triggerNextTick()
    }
    
    private func setupGrid() {
        cards = (0..<currentLevel.totalCards).map { Card(id: $0, isLit: false) }
    }
    
    private func updateLevelBasedOnTime() {
        let previousLevel = currentLevel
        if timeElapsed < 15.0 { currentLevel = .l1 }
        else if timeElapsed < 30.0 { currentLevel = .l2 }
        else if timeElapsed < 45.0 { currentLevel = .l3 }
        else { currentLevel = .l4 }
        
        if previousLevel != currentLevel {
            withAnimation(.easeInOut) { setupGrid() }
        }
    }
    
    private func triggerNextTick() {
        lastTickTime = timeElapsed
        for i in 0..<cards.count { cards[i].isLit = false }
        guard !cards.isEmpty else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            if currentLevel == .l4 && cards.count >= 2 {
                let firstRandom = Int.random(in: 0..<cards.count)
                var secondRandom = Int.random(in: 0..<cards.count)
                while secondRandom == firstRandom { secondRandom = Int.random(in: 0..<cards.count) }
                cards[firstRandom].isLit = true
                cards[secondRandom].isLit = true
            } else {
                cards[Int.random(in: 0..<cards.count)].isLit = true
            }
        }
    }
    
    private func handleCardTap(card: Card) {
        if let index = cards.firstIndex(where: { $0.id == card.id }) {
            if cards[index].isLit {
                score += 1
                withAnimation(.easeOut(duration: 0.1)) { cards[index].isLit = false }
            } else {
                if score > 0 { score -= 1 }
            }
        }
    }
    
    private func endGame() {
        isGameOver = true
        if score > highScore { highScore = score }
    }
}

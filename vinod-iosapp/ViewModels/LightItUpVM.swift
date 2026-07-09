import Foundation
import SwiftUI
import Combine

class LightItUpVM: ObservableObject {
    // MARK: - Published Properties
    @Published var cards: [Card] = []
    @Published var score = 0
    @Published var highScore = 0
    @Published var timeRemaining = 60
    @Published var roundTime = 0
    @Published var isRunning = false
    @Published var gameOver = false
    @Published var currentLevel: Level = .l1
    @Published var lives = 3
    @Published var showLevelUp = false
    @Published var missedTaps = 0
    @Published var comboCount = 0
    @Published var maxCombo = 0
    
    // MARK: - Public Constants
    let maxLives = 3
    let maxRoundTime = 60
    
    // MARK: - Private Properties
    private var timer: Timer?
    private var spawnTimer: Timer?
    private var levelTimer: Timer?
    private var dimTimer: Timer?
    
    // MARK: - Init
    init() {
        loadHighScore()
    }
    
    // MARK: - Public Methods
    
    func startGame() {
        resetGame()
        isRunning = true
        gameOver = false
        
        setupCards(for: .l1)
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.updateTimer()
        }
        
        levelTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.updateLevel()
        }
        
        spawnTimer = Timer.scheduledTimer(withTimeInterval: currentLevel.litWindow, repeats: true) { [weak self] _ in
            self?.spawnLights()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.spawnLights()
        }
    }
    
    func handleCardTap(index: Int) {
        guard isRunning, index < cards.count else { return }
        
        if cards[index].isLit {
            // ✅ Correct tap!
            cards[index].isLit = false
            score += 1
            comboCount += 1
            
            if comboCount > maxCombo {
                maxCombo = comboCount
            }
            
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            
            withAnimation(.spring(response: 0.3)) {
                // Visual feedback
            }
        } else if isRunning {
            // ❌ Wrong tap - Penalty
            lives -= 1
            missedTaps += 1
            comboCount = 0
            
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred()
            
            withAnimation(.easeInOut(duration: 0.2)) {
                // Flash red effect
            }
            
            if lives <= 0 {
                endGame()
            }
        }
    }
    
    func resetGame() {
        score = 0
        timeRemaining = maxRoundTime
        roundTime = 0
        currentLevel = .l1
        lives = maxLives
        gameOver = false
        isRunning = false
        cards = []
        missedTaps = 0
        showLevelUp = false
        comboCount = 0
        maxCombo = 0
        
        timer?.invalidate()
        timer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
        levelTimer?.invalidate()
        levelTimer = nil
        dimTimer?.invalidate()
        dimTimer = nil
    }
    
    func endGame() {
        isRunning = false
        gameOver = true
        
        timer?.invalidate()
        timer = nil
        spawnTimer?.invalidate()
        spawnTimer = nil
        levelTimer?.invalidate()
        levelTimer = nil
        dimTimer?.invalidate()
        dimTimer = nil
        
        cards = []
        
        if score > highScore {
            highScore = score
            saveHighScore()
        }
    }
    
    // MARK: - Private Methods
    
    private func setupCards(for level: Level) {
        cards = Array(repeating: Card(), count: level.gridSize)
    }
    
    private func updateTimer() {
        if timeRemaining > 0 {
            timeRemaining -= 1
            roundTime += 1
        } else {
            endGame()
        }
    }
    
    private func updateLevel() {
        let newLevel: Level
        
        switch roundTime {
        case 0..<15:
            newLevel = .l1
        case 15..<30:
            newLevel = .l2
        case 30..<45:
            newLevel = .l3
        default:
            newLevel = .l4
        }
        
        if newLevel != currentLevel {
            currentLevel = newLevel
            showLevelUp = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
                self?.showLevelUp = false
            }
            
            setupCards(for: newLevel)
            
            spawnTimer?.invalidate()
            spawnTimer = Timer.scheduledTimer(withTimeInterval: currentLevel.litWindow, repeats: true) { [weak self] _ in
                self?.spawnLights()
            }
        }
    }
    
    private func spawnLights() {
        guard isRunning else { return }
        
        for i in 0..<cards.count {
            cards[i].isLit = false
        }
        
        dimTimer?.invalidate()
        
        let litCount = currentLevel.litCount
        var indices = Array(0..<cards.count).shuffled()
        
        for i in 0..<min(litCount, indices.count) {
            cards[indices[i]].isLit = true
        }
        
        dimTimer = Timer.scheduledTimer(withTimeInterval: currentLevel.litWindow, repeats: false) { [weak self] _ in
            guard let self = self, self.isRunning else { return }
            
            for i in 0..<self.cards.count {
                if self.cards[i].isLit {
                    self.lives -= 1
                    self.missedTaps += 1
                    self.comboCount = 0
                    self.cards[i].isLit = false
                    
                    if self.lives <= 0 {
                        self.endGame()
                        return
                    }
                }
            }
        }
    }
    
    // MARK: - High Score Persistence
    
    private func loadHighScore() {
        highScore = UserDefaults.standard.integer(forKey: "lightItUpHighScore")
    }
    
    private func saveHighScore() {
        UserDefaults.standard.set(highScore, forKey: "lightItUpHighScore")
    }
}

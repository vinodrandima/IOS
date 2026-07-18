import SwiftUI
import CoreLocation
struct QuizRushView: View {
    @StateObject private var viewModel = QuizRushVM()
    @StateObject private var statsVM = StatsVM()
    @StateObject private var locationService = LocationService()
    @Environment(\.dismiss) private var dismiss
    @State private var hasLoaded = false
    @State private var gameEnded = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                GlassBackgroundView().ignoresSafeArea()
                
                Group {
                    switch viewModel.viewState {
                    case .idle:
                        WelcomeView(viewModel: viewModel)
                        
                    case .loading:
                        ProgressView("Loading Questions...") // Native Apple Spinner
                        
                    case .loaded:
                        if viewModel.isGameComplete {
                            ResultsView(
                                viewModel: viewModel,
                                onPlayAgain: {
                                    viewModel.restartGame()
                                    Task { await viewModel.loadQuestions() }
                                    gameEnded = false
                                }
                            )
                            .onAppear {
                                if !gameEnded {
                                    gameEnded = true
                                    saveGameResult()
                                }
                            }
                        } else if let question = viewModel.currentQuestion {
                            QuestionView(
                                viewModel: viewModel,
                                question: question
                            )
                        }
                        
                    case .failed(let message):
                        ErrorView(
                            message: message,
                            retryAction: {
                                Task { await viewModel.retryLoad() }
                            }
                        )
                    }
                }
            }
            .navigationTitle("Quiz Rush")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if case .loaded = viewModel.viewState {
                        HStack(spacing: 8) {
                            if viewModel.streak > 0 {
                                Text("Streak: \(viewModel.streak)")
                                    .fontWeight(.bold)
                                    .foregroundColor(.orange)
                            }
                            Text("Score: \(viewModel.score)")
                                .fontWeight(.semibold)
                                .foregroundColor(.purple)
                        }
                        .font(.subheadline)
                    }
                }
            }
        }
        .task {
            if !hasLoaded, case .idle = viewModel.viewState {
                hasLoaded = true
                await viewModel.loadQuestions()
            }
        }
        .onAppear {
            locationService.requestPermission()
        }
    }
    
    func saveGameResult() {
        let location = locationService.bestAvailableLocation
        let session = GameSession(
            mode: .quiz,
            score: viewModel.score,
            timestamp: Date(),
            latitude: location.latitude,
            longitude: location.longitude
        )
        statsVM.saveSession(session)
        print("✅ Saved Quiz Rush Score: \(viewModel.score) @ (\(location.latitude), \(location.longitude))")
    }
}

// MARK: - Welcome View
struct WelcomeView: View {
    @ObservedObject var viewModel: QuizRushVM
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Text("Quiz Rush")
                .font(.title)
                .fontWeight(.bold)
            
            Text("10 trivia questions. Test your general knowledge.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Spacer()
            
            Button(action: {
                Task { await viewModel.loadQuestions() }
            }) {
                Text("Start Quiz")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .shadow(color: .purple.opacity(0.3), radius: 8)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Question View
struct QuestionView: View {
    @ObservedObject var viewModel: QuizRushVM
    let question: Question
    
    private var shuffledAnswers: [String] {
        question.shuffledAnswers
    }
    
    var body: some View {
        VStack(spacing: 24) {
            
            // Progress Section
            VStack(spacing: 8) {
                HStack {
                    Text("Question \(viewModel.currentIndex + 1) of \(viewModel.totalQuestions)")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                ProgressView(value: viewModel.progress)
                    .tint(.purple)
            }
            .padding(.horizontal, 20)
            
            // Question Card
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(question.category.uppercased())
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(question.difficulty.uppercased())
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(difficultyColor(question.difficulty))
                }
                
                Text(question.question)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
            .glassmorphic(cornerRadius: 12)
            .padding(.horizontal, 20)
            
            // Answers List
            VStack(spacing: 12) {
                ForEach(shuffledAnswers, id: \.self) { answer in
                    AnswerButton(
                        answer: answer,
                        isSelected: viewModel.selectedAnswer == answer,
                        isCorrect: answer == question.correctAnswer,
                        showResult: viewModel.showResult,
                        action: {
                            viewModel.selectAnswer(answer)
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // Next Button
            if viewModel.showResult {
                Button(action: {
                    viewModel.nextQuestion()
                }) {
                    Text(viewModel.isGameComplete ? "See Results" : "Next Question")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(viewModel.isGameComplete ? Color.green : Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .shadow(color: (viewModel.isGameComplete ? Color.green : Color.purple).opacity(0.3), radius: 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .padding(.vertical)
    }
    
    private func difficultyColor(_ difficulty: String) -> Color {
        switch difficulty.lowercased() {
        case "easy": return .green
        case "medium": return .orange
        case "hard": return .red
        default: return .secondary
        }
    }
}

// MARK: - Answer Button
struct AnswerButton: View {
    let answer: String
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(answer)
                .font(.body)
                .foregroundColor(textColor)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(backgroundColor)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(isSelected ? Color.purple.opacity(0.4) : Color.white.opacity(0.15), lineWidth: 1)
                        )
                )
        }
        .disabled(showResult)
    }
    
    private var backgroundColor: Color {
        if !showResult {
            return isSelected ? Color.purple.opacity(0.15) : Color.white.opacity(0.04)
        }
        if isCorrect { return Color.green.opacity(0.15) }
        if isSelected && !isCorrect { return Color.red.opacity(0.15) }
        return Color.white.opacity(0.04)
    }
    
    private var textColor: Color {
        if !showResult { return isSelected ? .purple : .primary }
        if isCorrect { return .green }
        if isSelected && !isCorrect { return .red }
        return .secondary
    }
}

// MARK: - Results View
struct ResultsView: View {
    let viewModel: QuizRushVM
    let onPlayAgain: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("Quiz Complete")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(spacing: 4) {
                Text("\(viewModel.correctCount) / \(viewModel.totalQuestions)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Text("Correct Answers")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
            
            // Clean Native List View Style
            VStack(spacing: 0) {
                StatRow(label: "Correct", value: "\(viewModel.correctCount)", color: .green)
                Divider().padding(.leading, 16)
                StatRow(label: "Incorrect", value: "\(viewModel.wrongCount)", color: .red)
                Divider().padding(.leading, 16)
                StatRow(label: "Best Streak", value: "\(viewModel.maxStreak)", color: .orange)
                Divider().padding(.leading, 16)
                StatRow(label: "Total Score", value: "\(viewModel.score)", color: .purple)
            }
            .glassmorphic(cornerRadius: 12)
            .padding(.horizontal, 20)
            
            Spacer()
            
            Button(action: onPlayAgain) {
                Text("Play Again")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .shadow(color: .purple.opacity(0.3), radius: 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
    }
}

// MARK: - Stat Row
struct StatRow: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.primary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .foregroundColor(color)
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
    }
}

// MARK: - Error View
struct ErrorView: View {
    let message: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Text("Connection Error")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Spacer()
            
            Button(action: retryAction) {
                Text("Try Again")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .shadow(color: .purple.opacity(0.3), radius: 8)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }
}

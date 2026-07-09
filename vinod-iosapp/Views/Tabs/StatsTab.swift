import SwiftUI
import Charts

struct StatsTab: View {
    @StateObject private var statsVM = StatsVM()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    
                    // MARK: - Premium Analytics Cards
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("PERFORMANCE OVERVIEW")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(1.2)
                            .padding(.horizontal, 4)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            StatSummaryCard(title: "Quiz Rush", score: statsVM.bestScore(for: .quiz), color: .blue)
                            StatSummaryCard(title: "Tap Frenzy", score: statsVM.bestScore(for: .tap), color: .orange)
                            
                            StatSummaryCard(title: "Light It Up", score: statsVM.bestScore(for: .light), color: .purple)
                                .gridCellColumns(2)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // MARK: - Modern Chart Section
                    VStack(alignment: .leading, spacing: 14) {
                        Text("SCORE COMPARISON")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                            .tracking(1.2)
                            .padding(.horizontal, 4)
                        
                        VStack {
                            Chart {
                                ForEach(GameMode.allCases, id: \.self) { mode in
                                    
                                    BarMark(
                                        x: .value("Game", mode.rawValue),
                                        y: .value("Best Score", statsVM.bestScore(for: mode)),
                                        width: .fixed(32)
                                    )
                                    .foregroundStyle(modeColor(for: mode).gradient)
                                    .cornerRadius(6) // Rounded top corners
                                }
                            }
                            .frame(height: 180)
                            
                            .chartXAxis {
                                AxisMarks { value in
                                    AxisValueLabel()
                                        .font(.system(size: 12, weight: .medium))
                                }
                            }
                            .chartYAxis {
                                AxisMarks { _ in
                                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(Color(.separator))
                                    AxisValueLabel()
                                }
                            }
                        }
                        .padding(20)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 16)
                    
                }
                .padding(.vertical, 20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Analytics") 
            .refreshable {
                statsVM.loadSessions()
            }
        }
    }
    

    private func modeColor(for mode: GameMode) -> Color {
        switch mode {
        case .quiz: return .blue
        case .tap: return .orange
        case .light: return .purple
        }
    }
}

// MARK: - Premium Score Summary Card
struct StatSummaryCard: View {
    let title: String
    let score: Int
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
                
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            
            Text("\(score)")
                .font(.system(.title, design: .rounded))
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
    }
}

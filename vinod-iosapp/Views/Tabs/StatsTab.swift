import SwiftUI
import Charts

struct StatsTab: View {
    @StateObject private var statsVM = StatsVM()

    private var lightSessions: [GameSession] { statsVM.sessions.filter { $0.mode == .light } }
    private var tapSessions:   [GameSession] { statsVM.sessions.filter { $0.mode == .tap   } }
    private var quizSessions:  [GameSession] { statsVM.sessions.filter { $0.mode == .quiz  } }

    var body: some View {
        NavigationStack {
            ZStack {
                GlassBackgroundView().ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 22) {

                        // ── Best Score Overview ───────────────────
                        VStack(alignment: .leading, spacing: 10) {
                            Text("BEST SCORES")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.secondary)
                                .tracking(1.2)

                            HStack(spacing: 10) {
                                bestCard(name: "Light It Up", icon: "lightbulb.fill",
                                         score: statsVM.bestScore(for: .light), color: .purple)
                                bestCard(name: "Tap Frenzy", icon: "hand.tap.fill",
                                         score: statsVM.bestScore(for: .tap), color: .orange)
                                bestCard(name: "Quiz Rush", icon: "brain.head.profile",
                                         score: statsVM.bestScore(for: .quiz), color: .blue)
                            }
                        }

                        // ── Per-game score charts ─────────────────
                        scoreChartCard(
                            name: "Light It Up", icon: "lightbulb.fill",
                            color: .purple, sessions: lightSessions
                        )
                        scoreChartCard(
                            name: "Tap Frenzy", icon: "hand.tap.fill",
                            color: .orange, sessions: tapSessions
                        )
                        scoreChartCard(
                            name: "Quiz Rush", icon: "brain.head.profile",
                            color: .blue, sessions: quizSessions
                        )

                        Spacer(minLength: 30)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                }
            }
            .navigationTitle("Analytics")
            .refreshable { statsVM.loadSessions() }
            .onAppear    { statsVM.loadSessions() }
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: - Best Score Card
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private func bestCard(name: String, icon: String,
                          score: Int, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
            Text("\(score)")
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text("Best")
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .glassmorphic(cornerRadius: 14)
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: - Score Chart Card
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private func scoreChartCard(name: String, icon: String,
                                color: Color,
                                sessions: [GameSession]) -> some View {
        VStack(alignment: .leading, spacing: 0) {

            // ── Header ─────────────────────────────────────────
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
                Text(name)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Spacer()
                Text("\(sessions.count) played")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 12)

            Divider().opacity(0.15)

            // ── Chart or empty ─────────────────────────────────
            if sessions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "chart.bar")
                        .font(.system(size: 28))
                        .foregroundColor(color.opacity(0.3))
                    Text("No sessions yet")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
            } else {
                let data = prepareData(sessions: sessions)
                let best  = data.map(\.score).max() ?? 1
                let avg   = Double(data.map(\.score).reduce(0, +)) / max(1, Double(data.count))

                // ── Bar Chart ─────────────────────────────────
                Chart {
                    // Avg reference line
                    RuleMark(y: .value("Avg", avg))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        .foregroundStyle(color.opacity(0.4))

                    ForEach(data) { d in
                        BarMark(
                            x: .value("Session", "S\(d.index)"),
                            y: .value("Score", d.score)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                        .foregroundStyle(
                            d.score == best
                            ? color.opacity(1.0)
                            : color.opacity(0.55)
                        )
                    }
                }
                .chartPlotStyle { plot in
                    plot.frame(height: 160)
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .font(.system(size: 9))
                    }
                }
                .chartYAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
                            .foregroundStyle(Color.secondary.opacity(0.3))
                        AxisValueLabel()
                            .font(.system(size: 9))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 10)

                Divider().opacity(0.15)

                // ── Stats Row ─────────────────────────────────
                HStack {
                    statItem(label: "BEST",  value: "\(best)", color: color)
                    Spacer()
                    statItem(label: "AVG",   value: String(format: "%.1f", avg), color: .secondary)
                    Spacer()
                    statItem(label: "WORST", value: "\(data.map(\.score).min() ?? 0)", color: .secondary)
                    Spacer()
                    statItem(label: "TOTAL", value: "\(data.count)", color: .secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
        }
        .glassmorphic(cornerRadius: 16)
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: - Stat item
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private func statItem(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 8, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(0.5)
        }
    }

    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    // MARK: - Data prep
    // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    private func prepareData(sessions: [GameSession]) -> [ChartDataPoint] {
        Array(sessions.suffix(12)).enumerated().map { i, s in
            ChartDataPoint(index: i + 1, score: s.score)
        }
    }
}

// ── Chart data model ────────────────────────────────────────────────
private struct ChartDataPoint: Identifiable {
    let id = UUID()
    let index: Int
    let score: Int
}

// MARK: - StatSummaryCard (kept for any external usage)
struct StatSummaryCard: View {
    let title: String
    let score: Int
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                    .shadow(color: color.opacity(0.5), radius: 3)
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(.secondary)
            }
            Text("\(score)")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassmorphic()
    }
}

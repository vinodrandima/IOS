import SwiftUI

struct HomeTab: View {
    var body: some View {
        NavigationView {
            ZStack {
                
                LinearGradient(
                    colors: [Color(#colorLiteral(red: 0.05098039216, green: 0.05490196078, blue: 0.09411764706, alpha: 1)), Color(#colorLiteral(red: 0.1176470588, green: 0.1176470588, blue: 0.1960784314, alpha: 1))],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                
                VStack {
                    HStack {
                        Circle()
                            .fill(Color.blue.opacity(0.15))
                            .frame(width: 280, height: 280)
                            .blur(radius: 70)
                            .offset(x: -50, y: -30)
                        Spacer()
                    }
                    Spacer()
                    HStack {
                        Spacer()
                        Circle()
                            .fill(Color.purple.opacity(0.15))
                            .frame(width: 300, height: 300)
                            .blur(radius: 80)
                            .offset(x: 60, y: 50)
                    }
                }
                
                VStack(spacing: 30) {
                    // Header Section
                    VStack(spacing: 10) {
                        Image(systemName: "medal.fill")
                            .font(.system(size: 75))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: .orange.opacity(0.3), radius: 15, x: 0, y: 5)
                        
                        Text("Games Toy")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Choose a game to play")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    .padding(.top, 40)
                    
                    Spacer()
                    
                    // Buttons List (Perfect Contrast & Navigation Fixed)
                    VStack(spacing: 18) {
                        NavigationLink(destination: QuizRushView()) {
                            AppButton(
                                title: "Quiz Rush",
                                subtitle: "High Score : 60",
                                icon: "brain.head.profile",
                                accentColor: .orange
                            )
                        }
                        
                        NavigationLink(destination: TapFrenzyView()) {
                            AppButton(
                                title: "Tap Frenzy",
                                subtitle: "High Score : 55",
                                icon: "hand.tap.fill",
                                accentColor: .blue
                            )
                        }
                        
                        NavigationLink(destination: LightItUpView()) {
                            AppButton(
                                title: "Light It Up",
                                subtitle: "High Score : 75",
                                icon: "lightbulb.fill",
                                accentColor: .green
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    .buttonStyle(PlainButtonStyle())
                    
                    Spacer()
                    
                    Text("")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Premium Dark Liquid Glass Button
struct AppButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let accentColor: Color 
    
    var body: some View {
        HStack(spacing: 18) {
            // Icon Container
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(accentColor.opacity(0.15))
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(accentColor)
            }
            
            // Text Details
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.body, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.white.opacity(0.45))
            }
            
            Spacer()
            
            // Arrow
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(.all, 16)
        .background(.ultraThinMaterial) // iOS Native Glass Effect
        .cornerRadius(22)
        // Glass Line Accent Border
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.2), .white.opacity(0.03), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 6)
    }
}

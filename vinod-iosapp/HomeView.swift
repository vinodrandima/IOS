import SwiftUI
import Combine

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 40) {
                    VStack(spacing: 10) {
                        Text("🎯 MINI GAME HUB")
                            .font(.system(.largeTitle, design: .rounded))
                            .fontWeight(.black)
                        
                        Text("BSC (Hons) Computing - iOS Dev")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 50)
                    
                    Spacer()
                    
                    // Game Selection Buttons via NavigationLink
                    VStack(spacing: 20) {
                        NavigationLink(destination: TapFrenzyView()) {
                            MenuButtonView(title: "🔥 Tap Frenzy", subtitle: "Catch the shrinking moving target", color: .blue)
                        }
                        
                        NavigationLink(destination: LightItUpView()) {
                            MenuButtonView(title: "💡 Light It Up", subtitle: "Tap the lit cards before dark", color: .purple)
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    Spacer()
                }
            }
        }
    }
}

// Subview for Home Menu Buttons
struct MenuButtonView: View {
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.white)
                .fontWeight(.bold)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(color)
        .cornerRadius(15)
        .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}

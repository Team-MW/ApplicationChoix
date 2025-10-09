import SwiftUI

struct ContentView: View {
    @State private var selectedGame: Int? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fond dégradé
                LinearGradient(
                    colors: [
                        Color(red: 75/255, green: 0/255, blue: 130/255),
                        Color(red: 45/255, green: 0/255, blue: 100/255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                // Cercles décoratifs
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 300, height: 300)
                    .offset(x: -150, y: -300)
                
                Circle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 250, height: 250)
                    .offset(x: 150, y: 350)
                
                VStack(spacing: 0) {
                    // En-tête avec bouton Premium
                    VStack(spacing: 12) {
                        HStack {
                            Spacer()
                            NavigationLink(destination: PremiumView()) {
                                HStack(spacing: 6) {
                                    Image(systemName: "crown.fill")
                                        .foregroundColor(.yellow)
                                    Text("Premium")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.yellow)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(20)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 40)
                        
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.yellow)
                            .shadow(color: .yellow.opacity(0.5), radius: 10)
                        
                        Text("Mini Jeux")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Choisissez votre jeu")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.bottom, 30)
                    
                    // Grille de jeux
                    ScrollView {
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 20),
                            GridItem(.flexible(), spacing: 20)
                        ], spacing: 20) {
                            GameCard(
                                icon: "hand.point.up.left.fill",
                                title: "Finger Chooser",
                                subtitle: "Choix aléatoire",
                                color: .blue,
                                destination: AnyView(FingerTouchGameView())
                            )
                            
                            GameCard(
                                icon: "bolt.fill",
                                title: "Réflexe",
                                subtitle: "Testez votre vitesse",
                                color: .green,
                                destination: AnyView(ReflexGameView())
                            )
                            
                            GameCard(
                                icon: "number.circle.fill",
                                title: "Nombre Aléatoire",
                                subtitle: "Générateur",
                                color: .orange,
                                destination: AnyView(RandomNumberGameView())
                            )
                            
                            GameCard(
                                icon: "bitcoinsign.circle.fill",
                                title: "Pile ou Face",
                                subtitle: "Lancez la pièce",
                                color: .yellow,
                                destination: AnyView(CoinFlipGameView())
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

struct GameCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let destination: AnyView
    
    @State private var isPressed = false
    
    var body: some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 15) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 35, height: 35)
                        .foregroundColor(color)
                }
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
            }
            .frame(height: 170)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.15),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .shadow(color: color.opacity(0.3), radius: isPressed ? 5 : 15, x: 0, y: isPressed ? 2 : 8)
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    isPressed = true
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
}

#Preview {
    ContentView()
}


import SwiftUI

struct ReflexGameView: View {
    @Environment(\.dismiss) var dismiss
    @State private var showTarget = false
    @State private var targetPosition: CGPoint = .zero
    @State private var reactionTime: Double? = nil
    @State private var startTime: Date? = nil
    @State private var tooSoon = false
    @State private var gameStarted = false
    @State private var attempts: [Double] = []
    @State private var showInstructions = true
    @State private var countdown = 0
    @State private var targetColor = Color.green
    
    var averageTime: Double? {
        guard !attempts.isEmpty else { return nil }
        return attempts.reduce(0, +) / Double(attempts.count)
    }
    
    var bestTime: Double? {
        attempts.min()
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Fond dégradé plus doux
                LinearGradient(
                    colors: [
                        Color(red: 75/255, green: 0/255, blue: 130/255),
                        Color(red: 45/255, green: 0/255, blue: 100/255)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // En-tête avec bouton retour
                    HStack {
                        Button(action: { dismiss() }) {
                            HStack(spacing: 5) {
                                Image(systemName: "chevron.left")
                                Text("Retour")
                            }
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(20)
                        }
                        
                        Spacer()
                        
                        // Statistiques compactes
                        if !attempts.isEmpty {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("Essais: \(attempts.count)")
                                    .font(.caption)
                                if let best = bestTime {
                                    Text("🏆 \(String(format: "%.3f s", best))")
                                        .font(.caption)
                                        .bold()
                                }
                            }
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(20)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // Zone de jeu principale
                    ZStack {
                        if showInstructions {
                            instructionsView
                        } else if countdown > 0 {
                            countdownView
                        } else if showTarget {
                            targetView(in: geometry.size)
                        } else if !gameStarted {
                            startButtonView
                        } else {
                            waitingView
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: 400)
                    
                    Spacer()
                    
                    // Résultats
                    resultsView
                        .padding(.bottom, 20)
                }
            }
            .onTapGesture {
                if gameStarted && !showTarget && !showInstructions && countdown == 0 {
                    tooSoon = true
                    gameStarted = false
                    
                    // Haptic feedback pour erreur
                    let impactMed = UIImpactFeedbackGenerator(style: .medium)
                    impactMed.impactOccurred()
                }
            }
        }
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.width > 100 {
                        dismiss()
                    }
                }
        )
        .navigationBarHidden(true)
    }
    
    // MARK: - Sous-vues
    
    var instructionsView: some View {
        VStack(spacing: 25) {
            Image(systemName: "bolt.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow)
            
            Text("Test de Réflexe")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            VStack(alignment: .leading, spacing: 15) {
                instructionRow(icon: "hand.tap.fill", text: "Appuyez sur 'Commencer'")
                instructionRow(icon: "eye.fill", text: "Attendez la cible verte")
                instructionRow(icon: "hand.point.up.left.fill", text: "Tapez le plus vite possible!")
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(15)
            
            Button(action: {
                withAnimation {
                    showInstructions = false
                }
            }) {
                Text("C'est parti!")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
                    .frame(maxWidth: 200)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.green, Color.green.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
                    .shadow(color: .green.opacity(0.5), radius: 10)
            }
        }
        .padding()
    }
    
    func instructionRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.yellow)
                .frame(width: 30)
            Text(text)
                .foregroundColor(.white)
            Spacer()
        }
    }
    
    var countdownView: some View {
        Text("\(countdown)")
            .font(.system(size: 100, weight: .bold))
            .foregroundColor(.white)
            .scaleEffect(countdown > 0 ? 1.2 : 0.5)
            .animation(.spring(response: 0.3), value: countdown)
    }
    
    func targetView(in size: CGSize) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [targetColor.opacity(0.8), targetColor],
                    center: .center,
                    startRadius: 10,
                    endRadius: 50
                )
            )
            .frame(width: 100, height: 100)
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.5), lineWidth: 3)
            )
            .shadow(color: targetColor.opacity(0.6), radius: 20)
            .position(targetPosition)
            .scaleEffect(showTarget ? 1 : 0.3)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: showTarget)
            .onTapGesture {
                if let start = startTime {
                    let time = Date().timeIntervalSince(start)
                    reactionTime = time
                    attempts.append(time)
                    
                    // Haptic feedback pour succès
                    let impactLight = UIImpactFeedbackGenerator(style: .light)
                    impactLight.impactOccurred()
                    
                    // Animation de disparition
                    withAnimation(.easeOut(duration: 0.2)) {
                        showTarget = false
                    }
                }
                gameStarted = false
            }
    }
    
    var startButtonView: some View {
        Button(action: startGame) {
            VStack(spacing: 12) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 50))
                Text("Commencer")
                    .font(.title2)
                    .bold()
            }
            .foregroundColor(.white)
            .frame(width: 200, height: 200)
            .background(
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.4), lineWidth: 2)
                    )
            )
            .shadow(color: .black.opacity(0.3), radius: 15)
        }
    }
    
    var waitingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(.white)
            
            Text("Préparez-vous...")
                .font(.title3)
                .foregroundColor(.white.opacity(0.9))
            
            Text("Ne touchez pas l'écran!")
                .font(.caption)
                .foregroundColor(.yellow)
        }
    }
    
    var resultsView: some View {
        VStack(spacing: 15) {
            if tooSoon {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text("Trop tôt! Attendez la cible.")
                }
                .font(.headline)
                .foregroundColor(.red)
                .padding()
                .background(Color.red.opacity(0.2))
                .cornerRadius(12)
                .transition(.scale.combined(with: .opacity))
            }
            
            if let time = reactionTime {
                VStack(spacing: 8) {
                    Text("Temps de réaction")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text(String(format: "%.3f s", time))
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(colorForTime(time))
                    
                    Text(messageForTime(time))
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding()
                .background(Color.white.opacity(0.15))
                .cornerRadius(15)
                .transition(.scale.combined(with: .opacity))
            }
            
            if let avg = averageTime, attempts.count > 1 {
                HStack(spacing: 30) {
                    VStack {
                        Text("Moyenne")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        Text(String(format: "%.3f s", avg))
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.3))
                        .frame(height: 40)
                    
                    VStack {
                        Text("Meilleur")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                        Text(String(format: "%.3f s", bestTime ?? 0))
                            .font(.headline)
                            .foregroundColor(.yellow)
                    }
                }
                .padding()
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding(.horizontal)
        .animation(.spring(), value: tooSoon)
        .animation(.spring(), value: reactionTime)
    }
    
    // MARK: - Fonctions
    
    func startGame() {
        reactionTime = nil
        tooSoon = false
        countdown = 3
        
        // Compte à rebours
        for i in 1...3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i)) {
                countdown = 3 - i
            }
        }
        
        // Démarrage après le compte à rebours
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            gameStarted = true
            
            // Délai aléatoire avant l'apparition de la cible
            let delay = Double.random(in: 1.0...4.0)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                if gameStarted {
                    startTime = Date()
                    
                    // Position aléatoire pour la cible
                    targetPosition = CGPoint(
                        x: CGFloat.random(in: 100...UIScreen.main.bounds.width - 100),
                        y: CGFloat.random(in: 200...500)
                    )
                    
                    // Couleur aléatoire occasionnelle
                    targetColor = Bool.random() && attempts.count > 2 ? Color.yellow : Color.green
                    
                    // Haptic feedback
                    let impactMed = UIImpactFeedbackGenerator(style: .medium)
                    impactMed.impactOccurred()
                    
                    withAnimation {
                        showTarget = true
                    }
                }
            }
        }
    }
    
    func colorForTime(_ time: Double) -> Color {
        if time < 0.2 {
            return .yellow
        } else if time < 0.3 {
            return .green
        } else if time < 0.4 {
            return .white
        } else {
            return .orange
        }
    }
    
    func messageForTime(_ time: Double) -> String {
        if time < 0.2 {
            return "🚀 Incroyable!"
        } else if time < 0.25 {
            return "⚡ Excellent!"
        } else if time < 0.3 {
            return "👍 Très bien!"
        } else if time < 0.4 {
            return "✓ Bien"
        } else {
            return "💪 Continuez!"
        }
    }
}

#Preview {
    ReflexGameView()
}

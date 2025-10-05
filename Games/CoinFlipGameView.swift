import SwiftUI

struct CoinFlipGameView: View {
    @Environment(\.dismiss) var dismiss
    @State private var rotationY: Double = 0
    @State private var showPile = true
    @State private var result: String? = nil
    @State private var isFlipping = false
    @State private var history: [(result: String, time: Date)] = []
    @State private var showStats = false
    @State private var scale: CGFloat = 1.0
    
    var pileCount: Int {
        history.filter { $0.result == "Pile" }.count
    }
    
    var faceCount: Int {
        history.filter { $0.result == "Face" }.count
    }
    
    var body: some View {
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
            
            VStack(spacing: 0) {
                // En-tête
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
                    
                    Button(action: { showStats.toggle() }) {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(.white.opacity(0.9))
                            .padding(12)
                            .background(Color.white.opacity(0.15))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 50)
                
                Spacer()
                
                // Titre
                VStack(spacing: 8) {
                    Image(systemName: "centsign.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.yellow)
                        .shadow(color: .yellow.opacity(0.5), radius: 10)
                    
                    Text("Pile ou Face")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    if !history.isEmpty {
                        Text("\(history.count) lancers")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    } else {
                        Text("Tapez sur la pièce")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.bottom, 20)
                
                // Pièce - Zone fixe pour éviter les décalages
                ZStack {
                    // Cercle de lumière derrière
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color.yellow.opacity(0.3),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 80,
                                endRadius: 140
                            )
                        )
                        .frame(width: 280, height: 280)
                        .blur(radius: 20)
                    
                    // La pièce
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.orange.opacity(0.8),
                                        Color.yellow
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 180, height: 180)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.4), lineWidth: 3)
                            )
                            .overlay(
                                VStack(spacing: 8) {
                                    Image(systemName: showPile ? "number.circle.fill" : "person.circle.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.white)
                                    
                                    Text(showPile ? "PILE" : "FACE")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .opacity(abs(sin(rotationY * .pi / 180)) > 0.1 ? 1 : 0)
                            )
                            .shadow(color: .yellow.opacity(0.6), radius: isFlipping ? 30 : 20)
                            .rotation3DEffect(
                                .degrees(rotationY),
                                axis: (x: 0, y: 1, z: 0),
                                perspective: 0.5
                            )
                            .scaleEffect(scale)
                    }
                    
                    // Particules scintillantes
                    if isFlipping {
                        ForEach(0..<12, id: \.self) { index in
                            Circle()
                                .fill(Color.yellow.opacity(0.8))
                                .frame(width: 6, height: 6)
                                .offset(
                                    x: cos(Double(index) * .pi / 6) * 120,
                                    y: sin(Double(index) * .pi / 6) * 120
                                )
                                .opacity(isFlipping ? 0 : 1)
                                .scaleEffect(isFlipping ? 2 : 0.5)
                        }
                    }
                }
                .frame(width: 300, height: 300)
                .padding(.vertical, 15)
                .onTapGesture {
                    if !isFlipping {
                        flipCoin()
                    }
                }
                
                // Résultat
                Group {
                    if let result = result {
                        VStack(spacing: 12) {
                            Text("Résultat")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                            
                            HStack(spacing: 10) {
                                Image(systemName: result == "Pile" ? "number.circle.fill" : "person.circle.fill")
                                    .font(.title)
                                Text(result)
                                    .font(.system(size: 40, weight: .bold))
                            }
                            .foregroundColor(result == "Pile" ? .yellow : .orange)
                        }
                        .padding()
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(15)
                        .transition(.scale.combined(with: .opacity))
                    } else if !isFlipping && history.isEmpty {
                        VStack(spacing: 15) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.white.opacity(0.6))
                            
                            Text("Touchez la pièce\npour la lancer")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                        }
                        .padding()
                    }
                }
                .frame(height: 90)
                
                // Statistiques rapides
                if !history.isEmpty {
                    HStack(spacing: 40) {
                        StatItem(icon: "number.circle.fill", label: "Pile", count: pileCount, color: .yellow)
                        
                        Divider()
                            .background(Color.white.opacity(0.3))
                            .frame(height: 50)
                        
                        StatItem(icon: "person.circle.fill", label: "Face", count: faceCount, color: .orange)
                    }
                    .padding(.vertical, 15)
                    .padding(.horizontal, 20)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(15)
                    .padding(.horizontal)
                }
                
                // Bouton recommencer
                if !history.isEmpty {
                    Button(action: {
                        withAnimation {
                            history.removeAll()
                            result = nil
                            showPile = true
                            rotationY = 0
                        }
                    }) {
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Réinitialiser")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.red.opacity(0.6))
                        .cornerRadius(20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 15)
                }
                
                Spacer()
            }
            
            // Panneau des statistiques détaillées
            if showStats && !history.isEmpty {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showStats = false
                    }
                
                VStack(spacing: 25) {
                    HStack {
                        Text("Statistiques")
                            .font(.title2)
                            .bold()
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Button(action: { showStats = false }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }
                    
                    // Graphique en barres
                    HStack(alignment: .bottom, spacing: 40) {
                        VStack(spacing: 10) {
                            VStack {
                                Text("\(pileCount)")
                                    .font(.title)
                                    .bold()
                                    .foregroundColor(.white)
                                
                                Rectangle()
                                    .fill(Color.yellow)
                                    .frame(width: 60, height: CGFloat(pileCount) * 15 + 20)
                                    .cornerRadius(8)
                            }
                            
                            VStack(spacing: 5) {
                                Image(systemName: "number.circle.fill")
                                    .foregroundColor(.yellow)
                                Text("Pile")
                                    .font(.headline)
                                    .foregroundColor(.white)
                            }
                        }
                        
                        VStack(spacing: 10) {
                            VStack {
                                Text("\(faceCount)")
                                    .font(.title)
                                    .bold()
                                    .foregroundColor(.white)
                                
                                Rectangle()
                                    .fill(Color.orange)
                                    .frame(width: 60, height: CGFloat(faceCount) * 15 + 20)
                                    .cornerRadius(8)
                            }
                            
                            VStack(spacing: 5) {
                                Image(systemName: "person.circle.fill")
                                    .foregroundColor(.orange)
                                Text("Face")
                                    .font(.headline)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .frame(height: 200)
                    
                    // Pourcentages
                    HStack(spacing: 20) {
                        PercentageCard(
                            title: "Pile",
                            percentage: history.isEmpty ? 0 : Double(pileCount) / Double(history.count) * 100,
                            color: .yellow
                        )
                        
                        PercentageCard(
                            title: "Face",
                            percentage: history.isEmpty ? 0 : Double(faceCount) / Double(history.count) * 100,
                            color: .orange
                        )
                    }
                    
                    Text("Total: \(history.count) lancers")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(25)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color(red: 60/255, green: 0/255, blue: 110/255))
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                )
                .padding(30)
                .shadow(radius: 30)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationBarHidden(true)
    }
    
    func flipCoin() {
        // Haptic feedback
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
        
        result = nil
        isFlipping = true
        rotationY = 0
        
        let totalFlips = 12
        let flipDuration = 0.08
        
        for i in 0..<totalFlips {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * flipDuration) {
                withAnimation(.easeInOut(duration: flipDuration)) {
                    rotationY += 180
                    showPile.toggle()
                    // Animation de scale plus subtile pour éviter les décalages
                    scale = 1.0 + sin(Double(i) * .pi / Double(totalFlips)) * 0.1
                }
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(totalFlips) * flipDuration) {
            let finalResult = Bool.random()
            showPile = finalResult
            result = finalResult ? "Pile" : "Face"
            history.append((result: result!, time: Date()))
            
            // Haptic pour le résultat
            let impactLight = UIImpactFeedbackGenerator(style: .light)
            impactLight.impactOccurred()
            
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                isFlipping = false
                scale = 1.0
            }
        }
    }
}

struct StatItem: View {
    let icon: String
    let label: String
    let count: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)
            
            Text("\(count)")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
            
            Text(label)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
        }
    }
}

struct PercentageCard: View {
    let title: String
    let percentage: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
            
            Text(String(format: "%.1f%%", percentage))
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(15)
    }
}

#Preview {
    CoinFlipGameView()
}

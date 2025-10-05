import SwiftUI

struct RandomNumberGameView: View {
    @Environment(\.dismiss) var dismiss
    @State private var number: Int? = nil
    @State private var isAnimating = false
    @State private var minValue = 1
    @State private var maxValue = 100
    @State private var showSettings = false
    @State private var history: [Int] = []
    @State private var rotationAngle: Double = 0
    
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
                    
                    Button(action: { showSettings.toggle() }) {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(.white.opacity(0.9))
                            .padding(12)
                            .background(Color.white.opacity(0.15))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                Spacer()
                
                // Titre et plage
                VStack(spacing: 8) {
                    Text("Nombre Aléatoire")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("De \(minValue) à \(maxValue)")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.bottom, 30)
                
                // Cercle principal avec le nombre
                ZStack {
                    // Cercle extérieur animé
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.cyan, .blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 8
                        )
                        .frame(width: 220, height: 220)
                        .rotationEffect(.degrees(rotationAngle))
                        .opacity(0.3)
                    
                    // Cercle principal
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.blue.opacity(0.8),
                                    Color.cyan.opacity(0.6)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )
                        .shadow(color: .cyan.opacity(0.5), radius: 20)
                    
                    // Nombre ou point d'interrogation
                    if let num = number {
                        Text("\(num)")
                            .font(.system(size: 70, weight: .bold))
                            .foregroundColor(.white)
                            .transition(.scale.combined(with: .opacity))
                    } else {
                        Image(systemName: "dice.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    // Particules animées
                    if isAnimating {
                        ForEach(0..<8, id: \.self) { index in
                            Circle()
                                .fill(Color.cyan)
                                .frame(width: 8, height: 8)
                                .offset(
                                    x: cos(Double(index) * .pi / 4) * 100,
                                    y: sin(Double(index) * .pi / 4) * 100
                                )
                                .opacity(isAnimating ? 0 : 1)
                                .scaleEffect(isAnimating ? 2 : 0.5)
                        }
                    }
                }
                .scaleEffect(isAnimating ? 1.1 : 1.0)
                .padding(.vertical, 40)
                
                // Bouton de génération
                Button(action: generateNumber) {
                    HStack(spacing: 12) {
                        Image(systemName: "shuffle")
                            .font(.title2)
                        Text(number == nil ? "Générer" : "Nouveau nombre")
                            .font(.title3)
                            .bold()
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: 280)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color.cyan, Color.blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
                    .shadow(color: .cyan.opacity(0.4), radius: 15)
                }
                .padding(.bottom, 20)
                
                // Historique
                if !history.isEmpty {
                    VStack(spacing: 12) {
                        Text("Historique (\(history.count))")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(history.reversed(), id: \.self) { num in
                                    Text("\(num)")
                                        .font(.title3)
                                        .bold()
                                        .foregroundColor(.white)
                                        .frame(width: 50, height: 50)
                                        .background(
                                            Circle()
                                                .fill(Color.white.opacity(0.15))
                                        )
                                }
                            }
                            .padding(.horizontal)
                        }
                        .frame(height: 60)
                        
                        Button(action: { history.removeAll() }) {
                            Text("Effacer l'historique")
                                .font(.caption)
                                .foregroundColor(.red.opacity(0.8))
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(15)
                    .padding(.horizontal)
                }
                
                Spacer()
            }
            
            // Panneau des paramètres
            if showSettings {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showSettings = false
                    }
                
                VStack(spacing: 25) {
                    Text("Paramètres")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Minimum: \(minValue)")
                                .foregroundColor(.white.opacity(0.9))
                            Slider(value: Binding(
                                get: { Double(minValue) },
                                set: { minValue = Int($0) }
                            ), in: 1...500, step: 1)
                            .accentColor(.cyan)
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Maximum: \(maxValue)")
                                .foregroundColor(.white.opacity(0.9))
                            Slider(value: Binding(
                                get: { Double(maxValue) },
                                set: { maxValue = Int($0) }
                            ), in: Double(minValue + 1)...1000, step: 1)
                            .accentColor(.cyan)
                        }
                        
                        // Boutons prédéfinis
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Plages prédéfinies:")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                            
                            HStack(spacing: 10) {
                                PresetButton(label: "1-10", min: 1, max: 10, minValue: $minValue, maxValue: $maxValue)
                                PresetButton(label: "1-100", min: 1, max: 100, minValue: $minValue, maxValue: $maxValue)
                                PresetButton(label: "1-1000", min: 1, max: 1000, minValue: $minValue, maxValue: $maxValue)
                            }
                        }
                    }
                    .padding()
                    
                    Button(action: { showSettings = false }) {
                        Text("Fermer")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.cyan)
                            .cornerRadius(15)
                    }
                }
                .padding()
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
        .onAppear {
            withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
                rotationAngle = 360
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

    
    func generateNumber() {
        // Vibration haptique
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
        
        // Animation
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isAnimating = true
        }
        
        // Génération du nombre
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let newNumber = Int.random(in: minValue...maxValue)
            number = newNumber
            history.append(newNumber)
            
            // Limiter l'historique à 10 éléments
            if history.count > 10 {
                history.removeFirst()
            }
            
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                isAnimating = false
            }
        }
    }
}

struct PresetButton: View {
    let label: String
    let min: Int
    let max: Int
    @Binding var minValue: Int
    @Binding var maxValue: Int
    
    var body: some View {
        Button(action: {
            minValue = min
            maxValue = max
        }) {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.cyan.opacity(0.3))
                .cornerRadius(10)
        }
    }
}

#Preview {
    RandomNumberGameView()
}

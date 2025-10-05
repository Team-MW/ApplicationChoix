import SwiftUI

struct FingerTouchGameView: View {
    @Environment(\.dismiss) var dismiss
    @State private var touches: [CGPoint] = []
    @State private var chosenFinger: Int? = nil
    @State private var isChoosing = false
    @State private var countdown = 3
    @State private var showInstructions = true
    @State private var fingerColors: [Color] = []
    @State private var history: [Int] = []
    @State private var numberOfFingers = 0
    @State private var showCountdown = false
    @State private var waitingMessage = ""
    
    var body: some View {
        GeometryReader { geometry in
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
                        
                        if !history.isEmpty {
                            Text("\(history.count) tours")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.15))
                                .cornerRadius(20)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 50)
                    
                    Spacer()
                    
                    if showInstructions {
                        instructionsView
                    } else if showCountdown && countdown > 0 {
                        countdownView
                    } else if let chosen = chosenFinger {
                        resultView(chosen: chosen)
                    } else {
                        waitingView(geometry: geometry)
                    }
                    
                    Spacer()
                    
                    // Historique
                    if !history.isEmpty && !showInstructions {
                        VStack(spacing: 12) {
                            Text("Historique")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.9))
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(history.reversed(), id: \.self) { num in
                                        VStack(spacing: 4) {
                                            Image(systemName: "hand.point.up.left.fill")
                                                .font(.title3)
                                                .foregroundColor(.blue)
                                            
                                            Text("#\(num)")
                                                .font(.caption)
                                                .bold()
                                                .foregroundColor(.white)
                                        }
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
                            
                            Button(action: {
                                withAnimation {
                                    history.removeAll()
                                }
                            }) {
                                Text("Effacer")
                                    .font(.caption)
                                    .foregroundColor(.red.opacity(0.8))
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(15)
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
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
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
                .shadow(color: .blue.opacity(0.5), radius: 10)
            
            Text("Finger Chooser")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            VStack(alignment: .leading, spacing: 15) {
                instructionRow(icon: "hand.point.up.left.fill", text: "Plusieurs personnes posent un doigt")
                instructionRow(icon: "clock.fill", text: "Gardez les doigts jusqu'au compte à rebours")
                instructionRow(icon: "sparkles", text: "Un doigt sera choisi au hasard!")
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(15)
            
            Button(action: {
                withAnimation {
                    showInstructions = false
                }
            }) {
                Text("Commencer")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
                    .frame(maxWidth: 200)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
                    .shadow(color: .blue.opacity(0.5), radius: 10)
            }
        }
        .padding()
    }
    
    func instructionRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 30)
            Text(text)
                .foregroundColor(.white)
            Spacer()
        }
    }
    
    var countdownView: some View {
        VStack(spacing: 30) {
            Text("Gardez vos doigts!")
                .font(.title2)
                .foregroundColor(.white)
            
            Text("\(countdown)")
                .font(.system(size: 100, weight: .bold))
                .foregroundColor(.yellow)
                .scaleEffect(countdown > 0 ? 1.2 : 0.5)
                .animation(.spring(response: 0.3), value: countdown)
        }
    }
    
    func resultView(chosen: Int) -> some View {
        VStack(spacing: 30) {
            Image(systemName: "hand.point.up.left.fill")
                .font(.system(size: 80))
                .foregroundColor(.yellow)
                .shadow(color: .yellow.opacity(0.6), radius: 20)
                .scaleEffect(1.2)
                .animation(.spring(response: 0.5, dampingFraction: 0.6), value: chosen)
            
            VStack(spacing: 12) {
                Text("Doigt choisi")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.8))
                
                Text("# \(chosen)")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.yellow)
            }
            .padding()
            .background(Color.white.opacity(0.15))
            .cornerRadius(20)
            
            Button(action: resetGame) {
                HStack(spacing: 10) {
                    Image(systemName: "arrow.counterclockwise")
                    Text("Recommencer")
                }
                .font(.title3)
                .bold()
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 15)
                .background(
                    LinearGradient(
                        colors: [Color.blue, Color.blue.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(25)
                .shadow(color: .blue.opacity(0.5), radius: 10)
            }
        }
        .padding()
    }
    
    func waitingView(geometry: GeometryProxy) -> some View {
        ZStack {
            VStack(spacing: 30) {
                VStack(spacing: 12) {
                    Text("Finger Chooser")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    if !waitingMessage.isEmpty {
                        Text(waitingMessage)
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                            .transition(.opacity)
                    } else {
                        Text("Posez vos doigts sur l'écran")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                // Zone tactile fixe
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: geometry.size.width - 40, height: 400)
                        .overlay(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(
                                    style: StrokeStyle(
                                        lineWidth: 3,
                                        dash: [10, 5]
                                    )
                                )
                                .foregroundColor(.white.opacity(0.3))
                        )
                    
                    if touches.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.white.opacity(0.4))
                            
                            Text("Touchez ici avec\nplusieurs doigts")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.6))
                                .multilineTextAlignment(.center)
                        }
                    } else {
                        GeometryReader { touchGeometry in
                            ForEach(Array(touches.enumerated()), id: \.offset) { index, point in
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [
                                                fingerColors[safe: index] ?? .blue,
                                                (fingerColors[safe: index] ?? .blue).opacity(0.3)
                                            ],
                                            center: .center,
                                            startRadius: 10,
                                            endRadius: 30
                                        )
                                    )
                                    .frame(width: 60, height: 60)
                                    .overlay(
                                        Text("\(index + 1)")
                                            .font(.title2)
                                            .bold()
                                            .foregroundColor(.white)
                                    )
                                    .position(point)
                                    .shadow(color: (fingerColors[safe: index] ?? .blue).opacity(0.6), radius: 15)
                            }
                        }
                    }
                }
                .frame(width: geometry.size.width - 40, height: 400)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .local)
                        .onChanged { value in
                            updateTouches(value.location)
                        }
                        .onEnded { _ in
                            if touches.count >= 2 {
                                startCountdown()
                            }
                        }
                )
                
                if !touches.isEmpty {
                    VStack(spacing: 10) {
                        Text("\(touches.count) doigt\(touches.count > 1 ? "s" : "") détecté\(touches.count > 1 ? "s" : "")")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        if touches.count < 2 {
                            Text("Il faut au moins 2 doigts")
                                .font(.subheadline)
                                .foregroundColor(.yellow)
                        } else {
                            Text("Retirez vos doigts pour lancer")
                                .font(.subheadline)
                                .foregroundColor(.green)
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.15))
                    .cornerRadius(15)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Fonctions
    
    func updateTouches(_ location: CGPoint) {
        if !isChoosing && chosenFinger == nil {
            if touches.isEmpty {
                touches.append(location)
                fingerColors.append(randomColor())
                updateWaitingMessage()
            } else {
                var isNewTouch = true
                for (index, touch) in touches.enumerated() {
                    let distance = sqrt(pow(location.x - touch.x, 2) + pow(location.y - touch.y, 2))
                    if distance < 50 {
                        touches[index] = location
                        isNewTouch = false
                        break
                    }
                }
                
                if isNewTouch && touches.count < 10 {
                    touches.append(location)
                    fingerColors.append(randomColor())
                    updateWaitingMessage()
                }
            }
            numberOfFingers = touches.count
        }
    }
    
    func updateWaitingMessage() {
        withAnimation {
            if touches.count == 1 {
                waitingMessage = "En attente d'autres joueurs..."
            } else if touches.count >= 2 {
                waitingMessage = "Retirez vos doigts pour lancer"
            }
        }
    }
    
    func startCountdown() {
        guard touches.count >= 2 else { return }
        
        isChoosing = true
        showCountdown = true
        countdown = 3
        
        let impactMed = UIImpactFeedbackGenerator(style: .medium)
        impactMed.impactOccurred()
        
        for i in 1...3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i)) {
                countdown = 3 - i
                let impactLight = UIImpactFeedbackGenerator(style: .light)
                impactLight.impactOccurred()
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            showCountdown = false
            chooseRandomFinger()
        }
    }
    
    func chooseRandomFinger() {
        if numberOfFingers >= 2 {
            let chosen = Int.random(in: 1...numberOfFingers)
            
            withAnimation {
                chosenFinger = chosen
            }
            
            history.append(chosen)
            
            let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
            impactHeavy.impactOccurred()
        }
    }
    
    func resetGame() {
        withAnimation {
            touches.removeAll()
            fingerColors.removeAll()
            chosenFinger = nil
            isChoosing = false
            countdown = 3
            numberOfFingers = 0
            showCountdown = false
            waitingMessage = ""
        }
    }
    
    func randomColor() -> Color {
        let colors: [Color] = [.blue, .purple, .pink, .cyan, .green, .orange, .red]
        return colors.randomElement() ?? .blue
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

#Preview {
    FingerTouchGameView()
}

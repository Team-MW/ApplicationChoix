import SwiftUI

struct FingerTouchGameView: View {
    @Environment(\.dismiss) var dismiss
    @State private var activeTouches: [UITouch: TouchInfo] = [:]
    @State private var chosenFinger: Int? = nil
    @State private var isChoosing = false
    @State private var countdown = 3
    @State private var showInstructions = true
    @State private var showCountdown = false
    @State private var waitingMessage = ""
    @State private var maxFingerCount = 0
    @State private var chosenColor: Color = .yellow
    
    struct TouchInfo {
        var position: CGPoint
        var color: Color
        var id: Int
    }
    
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
                    }
                    .padding(.horizontal)
                    .padding(.top, 50)
                    
                    Spacer()
                    
                    if showInstructions {
                        instructionsView
                    } else {
                        mainGameView(geometry: geometry)
                    }
                    
                    Spacer()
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
    
    // MARK: - Vue principale du jeu (compte à rebours + attente + résultat)
    
    @ViewBuilder
    func mainGameView(geometry: GeometryProxy) -> some View {
        ZStack {
            waitingView(geometry: geometry)
            
            if showCountdown && countdown > 0 {
                countdownOverlay
            }
            
            if let chosen = chosenFinger {
                victoryOverlay(chosen: chosen)
            }
        }
    }
    
    // ✅ Compte à rebours simplifié (sans fond transparent)
    var countdownOverlay: some View {
        VStack(spacing: 30) {
            Text("Gardez vos doigts!")
                .font(.title2)
                .foregroundColor(.white)
                .shadow(radius: 5)
            
            Text("\(countdown)")
                .font(.system(size: 100, weight: .bold))
                .foregroundColor(.yellow)
                .scaleEffect(countdown > 0 ? 1.2 : 0.5)
                .animation(.spring(response: 0.3), value: countdown)
                .shadow(radius: 10)
        }
    }
    
    func victoryOverlay(chosen: Int) -> some View {
        VStack(spacing: 30) {
            Text("Victory!")
                .font(.largeTitle)
                .bold()
                .foregroundColor(chosenColor)
                .shadow(color: chosenColor.opacity(0.7), radius: 20)
            
            Image(systemName: "hand.point.up.left.fill")
                .font(.system(size: 120))
                .foregroundColor(chosenColor)
                .shadow(color: chosenColor.opacity(0.7), radius: 20)
            
            VStack(spacing: 12) {
                Text("Doigt choisi")
                    .font(.headline)
                    .foregroundColor(chosenColor.opacity(0.8))
                
                Text("#\(chosen)")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(chosenColor)
            }
            .padding()
            .background(chosenColor.opacity(0.15))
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.6))
        .edgesIgnoringSafeArea(.all)
        .transition(.opacity)
    }
    
    // MARK: - Instructions View
    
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
                instructionRow(icon: "clock.fill", text: "Le compte à rebours démarre automatiquement")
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
    
    // MARK: - Zone tactile
    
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

                Spacer()
            }
            .padding()
            
            // 👉 La zone tactile prend toute la taille de l’écran
            ZStack {
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        Rectangle()
                            .stroke(
                                style: StrokeStyle(lineWidth: 3, dash: [10, 5])
                            )
                            .foregroundColor(.white.opacity(0.3))
                    )
                    .ignoresSafeArea()
                
                if activeTouches.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.4))
                        
                        Text("Touchez l’écran avec\nplusieurs doigts")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }
                } else {
                    ForEach(Array(activeTouches.values.sorted(by: { $0.id < $1.id })), id: \.id) { touchInfo in
                        if chosenFinger == nil || chosenFinger == touchInfo.id {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            chosenFinger == touchInfo.id ? chosenColor : touchInfo.color,
                                            (chosenFinger == touchInfo.id ? chosenColor : touchInfo.color).opacity(0.3)
                                        ],
                                        center: .center,
                                        startRadius: 10,
                                        endRadius: 30
                                    )
                                )
                                .frame(width: 180, height: 180)
                                .overlay(
                                    Text("\(touchInfo.id)")
                                        .font(.title2)
                                        .bold()
                                        .foregroundColor(.white)
                                )
                                .position(touchInfo.position)
                                .shadow(color: (chosenFinger == touchInfo.id ? chosenColor : touchInfo.color).opacity(0.6), radius: 15)
                        }
                    }
                }

                // 👉 La vue UIKit de détection couvre tout l’écran
                MultiTouchView(activeTouches: $activeTouches, onTouchesChanged: { count in
                    onTouchesChanged(count)
                })
                .ignoresSafeArea()
            }
        }
    }

    
    // MARK: - Fonctions
    
    func onTouchesChanged(_ count: Int) {
        withAnimation {
            if count == 1 {
                waitingMessage = "En attente d'autres joueurs..."
            } else if count >= 2 {
                waitingMessage = "Gardez vos doigts pour démarrer le compte à rebours"
            } else {
                waitingMessage = ""
            }
        }
        
        if !isChoosing && count >= 2 {
            isChoosing = true
            maxFingerCount = count
            startCountdown(fingerCount: count)
        }
    }
    
    func startCountdown(fingerCount: Int) {
        guard fingerCount >= 2 else {
            isChoosing = false
            return
        }
        
        countdown = 3
        showCountdown = true
        
        for i in 1...3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i)) {
                countdown = 3 - i
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            showCountdown = false
            chooseRandomFinger(from: fingerCount)
        }
    }
    
    func chooseRandomFinger(from count: Int) {
        let validTouches = activeTouches.values.sorted(by: { $0.id < $1.id })
        guard !validTouches.isEmpty else {
            resetGame()
            return
        }
        
        let chosenIndex = Int.random(in: 0..<validTouches.count)
        let chosenTouch = validTouches[chosenIndex]
        
        chosenFinger = chosenTouch.id
        chosenColor = chosenTouch.color
        
        activeTouches = activeTouches.filter { $0.value.id == chosenFinger }
        
        isChoosing = false
    }
    
    func resetGame() {
        withAnimation {
            activeTouches.removeAll()
            chosenFinger = nil
            isChoosing = false
            countdown = 3
            showCountdown = false
            waitingMessage = ""
            maxFingerCount = 0
            chosenColor = .yellow
        }
    }
}

import SwiftUI
import UIKit

// Bridge UIKit pour capter le multi-touch
struct MultiTouchView: UIViewRepresentable {
    @Binding var activeTouches: [UITouch: FingerTouchGameView.TouchInfo]
    var onTouchesChanged: (Int) -> Void

    func makeUIView(context: Context) -> TouchableView {
        let v = TouchableView()
        v.isMultipleTouchEnabled = true
        v.backgroundColor = .clear
        v.touchDelegate = context.coordinator
        return v
    }

    func updateUIView(_ uiView: TouchableView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(activeTouches: $activeTouches, onTouchesChanged: onTouchesChanged)
    }

    class Coordinator: TouchDelegate {
        @Binding var activeTouches: [UITouch: FingerTouchGameView.TouchInfo]
        var onTouchesChanged: (Int) -> Void
        var nextId = 1

        init(activeTouches: Binding<[UITouch: FingerTouchGameView.TouchInfo]>,
             onTouchesChanged: @escaping (Int) -> Void) {
            self._activeTouches = activeTouches
            self.onTouchesChanged = onTouchesChanged
        }

        func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            for touch in touches {
                guard activeTouches[touch] == nil, let view = touch.view else { continue }
                let id = nextId; nextId += 1
                let pos = touch.location(in: view)
                activeTouches[touch] = FingerTouchGameView.TouchInfo(
                    position: pos,
                    color: randomColor(),
                    id: id
                )
            }
            onTouchesChanged(activeTouches.count)
        }

        func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
            for touch in touches {
                guard let view = touch.view, activeTouches[touch] != nil else { continue }
                activeTouches[touch]?.position = touch.location(in: view)
            }
        }

        func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
            for touch in touches { activeTouches.removeValue(forKey: touch) }
            onTouchesChanged(activeTouches.count)
        }

        func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
            for touch in touches { activeTouches.removeValue(forKey: touch) }
            onTouchesChanged(activeTouches.count)
        }

        private func randomColor() -> Color {
            let colors: [Color] = [.blue, .purple, .pink, .cyan, .green, .orange, .red]
            return colors.randomElement() ?? .blue
        }
    }
}

// Protocole + UIView qui renvoie les évènements touch
protocol TouchDelegate: AnyObject {
    func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?)
    func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?)
    func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?)
    func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?)
}

final class TouchableView: UIView {
    weak var touchDelegate: TouchDelegate?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchDelegate?.touchesBegan(touches, with: event)
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchDelegate?.touchesMoved(touches, with: event)
    }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchDelegate?.touchesEnded(touches, with: event)
    }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchDelegate?.touchesCancelled(touches, with: event)
    }
}

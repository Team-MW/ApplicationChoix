import SwiftUI

struct SettingsView: View {
    var body: some View {
        ZStack {
            Color.purple
                .brightness(0.3)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Paramètres")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)

                Text("Ici tu pourras ajouter des options plus tard 🔧")
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
    }
}


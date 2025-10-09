import SwiftUI
// ⚠️ À faire plus tard : importer StoreKit quand tu veux activer les paiements réels
// import StoreKit

struct PremiumView: View {
    var body: some View {
        ZStack {
            // Fond de la page
            Color(red: 10/255, green: 14/255, blue: 40/255)
                .ignoresSafeArea()
            
            VStack(spacing: 25) {
                
                // Couronne Premium
                Image(systemName: "crown.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.yellow)
                    .padding(.top, 20)
                
                // Titre principal
                VStack(spacing: 6) {
                    Text("Switch to Premium")
                        .font(.title)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text("Get unlimited access and exclusive benefits")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                // Cartes de prix
                HStack(spacing: 20) {
                    // Plan mensuel
                    VStack(spacing: 8) {
                        Text("Monthly")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("10.99$")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("7 days free trial")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(width: 150, height: 120)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(red: 25/255, green: 30/255, blue: 70/255))
                    )
                    
                    // Plan annuel
                    VStack(spacing: 8) {
                        Text("Most Popular")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.orange)
                            .cornerRadius(10)
                        
                        Text("Annual")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text("399.99$")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("2 months free")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .frame(width: 150, height: 140)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(red: 35/255, green: 40/255, blue: 90/255))
                    )
                }
                
                // Liste des avantages
                VStack(alignment: .leading, spacing: 15) {
                    BenefitRow(text: "Access to premium content")
                    BenefitRow(text: "Ad-free experience")
                    BenefitRow(text: "Special trainings")
                    BenefitRow(text: "Expert support")
                    BenefitRow(text: "Current updates")
                }
                .padding(.horizontal, 40)
                .padding(.top, 10)
                
                Spacer()
                
                // 🚀 BOUTON D’ACHAT
                // ------------------------------------------------------------
                // 👉 C’est ici que tu vas brancher la logique de paiement réelle
                //    avec StoreKit (achats intégrés Apple).
                //    Pour l’instant, ce bouton est seulement visuel.
                // ------------------------------------------------------------
                Button(action: {
                    // TODO: Connecter ici ton système StoreKit plus tard
                    // Exemple futur :
                    // Task { await store.purchase(selectedProduct) }
                    print("⚠️ Paiement non actif : à connecter avec StoreKit")
                }) {
                    Text("49.99$ with Buy")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.blue, Color.purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .padding(.horizontal, 30)
                }
                // ------------------------------------------------------------
                
                // Conditions d’utilisation
                Text("Terms and Conditions")
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .padding(.bottom, 10)
            }
            .padding()
        }
        .navigationTitle("Premium")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// ✅ Composant réutilisable pour les avantages
struct BenefitRow: View {
    var text: String
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text(text)
                .foregroundColor(.white)
                .font(.subheadline)
            Spacer()
        }
    }
}

// Prévisualisation Xcode
#Preview {
    PremiumView()
}


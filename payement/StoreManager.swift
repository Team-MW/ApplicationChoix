import StoreKit

@MainActor
class StoreManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var purchasedIDs = Set<String>()
    
    // ID de tes abonnements créés sur App Store Connect
    let productIDs = ["premium_monthly", "premium_yearly"]
    
    func loadProducts() async {
        do {
            products = try await Product.products(for: productIDs)
        } catch {
            print("Erreur chargement produits : \(error)")
        }
    }
    
    func purchase(_ product: Product) async {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    purchasedIDs.insert(product.id)
                    await transaction.finish()
                    print("✅ Achat réussi : \(product.id)")
                } else {
                    print("⚠️ Achat non vérifié.")
                }
            case .userCancelled:
                print("❌ Achat annulé par l’utilisateur.")
            default:
                break
            }
        } catch {
            print("Erreur achat : \(error)")
        }
    }
}


// Cette page sert as régler l'option premium 

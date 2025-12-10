//
//  Product.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Product Model
/// Termék adatmodell
/// Ez reprezentál egy terméket a rendszerben
/// Használat: Dashboard product statistikákhoz, termék listákhoz
struct Product: Codable, Identifiable, Sendable {
    
    // MARK: - Properties
    
    /// Egyedi azonosító
    let id: Int
    
    /// Termék neve
    let name: String
    
    /// Termék leírása
    let description: String
    
    /// Ár (USD-ben)
    let price: Double
    
    /// Kategória
    let category: String
    
    /// Készleten van-e
    let inStock: Bool
    
    /// Értékelés (0.0 - 5.0)
    let rating: Double
    
    /// Értékelések száma
    let reviewCount: Int
    
    // MARK: - Computed Properties
    
    /// Formázott ár string reprezentáció
    /// Példa: "$99.99"
    var formattedPrice: String {
        String(format: "$%.2f", price)
    }
    
    /// Formázott értékelés
    /// Példa: "4.5 ⭐️ (120)"
    var formattedRating: String {
        String(format: "%.1f ⭐️ (%d)", rating, reviewCount)
    }
    
    /// Készlet státusz string
    /// UI-ban megjelenítendő szöveg
    var stockStatus: String {
        inStock ? "Készleten" : "Elfogyott"
    }
    
    /// Rövidített leírás (első 100 karakter)
    /// Használat: Lista nézetben ahol nincs hely a teljes leíráshoz
    var shortDescription: String {
        if description.count > 100 {
            return String(description.prefix(97)) + "..."
        }
        return description
    }
}

// MARK: - Architecture Notes
/*
 💰 Product Model Tervezési Döntések:
 
 1. Miért Double a price-nál?
    - Float pontatlan lehet nagy számoknál
    - Double 64-bit precision
    - Decimal még pontosabb lenne, de Double elég erre a célra
    - Production-ben pénzügyi app-oknál Decimal-t használj!
 
 2. Miért computed property-k?
    - formattedPrice: UI mindig konzisztens formátumot kap
    - stockStatus: Centralizált string-ek, könnyű lokalizálni később
    - shortDescription: Nem tárolunk redundáns adatot
 
 3. Sendable protocol:
    - Biztonságosan átadható Task-ok és Actor-ok között
    - Nincs mutable state, így nincs data race
    - Swift Concurrency requirement
 
 🎯 Computed Properties vs Stored Properties:
 
 Computed ✅:
 - Mindig naprakész
 - Nincs extra memória
 - Nem lehet desynchronizált
 
 Stored ❌:
 - Extra memória használat
 - Lehet elavult
 - Sync probléma lehet
 
 🔗 Adatfolyam:
 
 Mock API → JSON String → Codable Decode → Product → Cache → ViewModel → UI
 */

// MARK: - Mock Data
extension Product {
    /// Mock termék generálása teszteléshez
    static func mock(id: Int = 1) -> Product {
        let categories = ["Elektronika", "Ruházat", "Otthon", "Sport", "Könyv"]
        let names = [
            "iPhone 15 Pro", "MacBook Air", "Nike Air Max", 
            "Samsung TV", "Sony Fülhallgató", "Adidas Cipő",
            "IKEA Íróasztal", "Kotlin Könyv", "Gaming Egér"
        ]
        let descriptions = [
            "Prémium minőségű termék a legjobb anyagokból készítve. Tökéletes választás mindennapi használatra.",
            "Innovatív technológia és elegáns design találkozása. Hosszú élettartam és megbízhatóság.",
            "Kiváló teljesítmény versenyképes áron. Elégedett vásárlók kedvenc terméke."
        ]
        
        return Product(
            id: id,
            name: names.randomElement() ?? "Termék \(id)",
            description: descriptions.randomElement() ?? "Leírás \(id)",
            price: Double.random(in: 9.99...999.99),
            category: categories.randomElement() ?? "Általános",
            inStock: Bool.random(),
            rating: Double.random(in: 3.0...5.0),
            reviewCount: Int.random(in: 10...500)
        )
    }
    
    /// Mock termék lista generálása
    static func mockList(count: Int = 5) -> [Product] {
        (1...count).map { Product.mock(id: $0) }
    }
}

// MARK: - Preview Support
#if DEBUG
extension Product {
    /// Előre definiált példa termékek preview-khoz
    static let preview1 = Product(
        id: 1,
        name: "iPhone 15 Pro",
        description: "A legújabb iPhone modell A17 Pro chippel, ProMotion kijelzővel és titanium házzal.",
        price: 449999,
        category: "Elektronika",
        inStock: true,
        rating: 4.8,
        reviewCount: 1234
    )
    
    static let preview2 = Product(
        id: 2,
        name: "Nike Air Max 2024",
        description: "Kényelmes futócipő Air Max párnázással, lélegző anyagból.",
        price: 34990,
        category: "Sport",
        inStock: false,
        rating: 4.5,
        reviewCount: 567
    )
    
    static let preview3 = Product(
        id: 3,
        name: "MacBook Air M3",
        description: "Ultrakönnyen hordozható laptop Apple M3 chippel, 18 órás akkumulátor-üzemidővel.",
        price: 499990,
        category: "Elektronika",
        inStock: true,
        rating: 4.9,
        reviewCount: 890
    )
}
#endif

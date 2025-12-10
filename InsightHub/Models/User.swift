//
//  User.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - User Model
/// Felhasználó adatmodell
/// Ez reprezentál egy felhasználót a rendszerben
/// Használat: Dashboard user statistikákhoz, user listákhoz
struct User: Codable, Identifiable, Sendable {
    
    // MARK: - Properties
    
    /// Egyedi azonosító
    /// Identifiable protocol követelmény - SwiftUI List/ForEach-hez szükséges
    let id: Int
    
    /// Felhasználó teljes neve
    let name: String
    
    /// Email cím
    let email: String
    
    /// Cégnév (opcionális)
    let company: String?
    
    /// Telefon (opcionális)
    let phone: String?
    
    /// Város (opcionális)
    let city: String?
    
    // MARK: - Computed Properties
    
    /// Megjelenítési név - használd ezt az UI-ban
    /// Ha nincs név, akkor email-t ad vissza
    var displayName: String {
        name.isEmpty ? email : name
    }
    
    /// Kezdőbetűk generálása (pl. avatar placeholder-hez)
    /// "John Doe" → "JD"
    var initials: String {
        let components = name.components(separatedBy: " ")
        let firstInitial = components.first?.first.map(String.init) ?? ""
        let lastInitial = components.count > 1 ? components.last?.first.map(String.init) ?? "" : ""
        return (firstInitial + lastInitial).uppercased()
    }
}

// MARK: - Architecture Notes
/*
 📐 Miért struct és nem class?
 
 ✅ struct = value type
    - Másolás értékként történik, nem referencia
    - Nincs memory leak veszély
    - Thread-safe alapból (immutable)
    - SwiftUI preferálja a value type-okat
 
 ✅ Codable protocol
    - Automatikus JSON ↔ Swift konverzió
    - Encoding és Decoding support
    - Működik async/await URLSession-nel
 
 ✅ Identifiable protocol
    - SwiftUI List és ForEach igényli
    - `id` property-t kell implementálni
    - Egyedi azonosítás collection-ökben
 
 ✅ Sendable protocol
    - Swift Concurrency biztonság
    - Garantálja, hogy biztonságosan átadható actor-ok között
    - struct automatikusan Sendable, ha minden property-je az
    - Nincs data race veszély async környezetben
 
 🎯 Computed Properties Előnyei:
 
 - displayName: Mindig konzisztens megjelenítés
 - initials: UI komponensek újrafelhasználhatók
 - Nincs redundáns adat tárolás
 - Mindig naprakész, nincs sync probléma
 
 🔗 Kapcsolat más rétegekkel:
 
 API Response → Codable Decoding → User struct → Service → ViewModel → View
 */

// MARK: - Mock Data
extension User {
    /// Mock felhasználó generálása teszteléshez
    /// Használat: Preview-k, unit tesztek, development
    static func mock(id: Int = 1) -> User {
        User(
            id: id,
            name: "Mock User \(id)",
            email: "user\(id)@example.com",
            company: "Tech Corp \(id)",
            phone: "+36 30 123 \(String(format: "%04d", id))",
            city: ["Budapest", "Debrecen", "Szeged", "Pécs", "Győr"].randomElement()
        )
    }
    
    /// Mock felhasználó lista generálása
    /// Használat: Preview-k nagy adathalmazhoz
    static func mockList(count: Int = 5) -> [User] {
        (1...count).map { User.mock(id: $0) }
    }
}

// MARK: - Preview Support
#if DEBUG
extension User {
    /// Előre definiált példa felhasználók preview-khoz
    static let preview1 = User(
        id: 1,
        name: "Kovács János",
        email: "kovacs.janos@example.com",
        company: "Innovate Kft.",
        phone: "+36 30 123 4567",
        city: "Budapest"
    )
    
    static let preview2 = User(
        id: 2,
        name: "Nagy Anna",
        email: "nagy.anna@example.com",
        company: "Design Studio",
        phone: "+36 20 987 6543",
        city: "Szeged"
    )
    
    static let preview3 = User(
        id: 3,
        name: "Szabó Péter",
        email: "szabo.peter@example.com",
        company: nil,
        phone: nil,
        city: "Debrecen"
    )
}
#endif

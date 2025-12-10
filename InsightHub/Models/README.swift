//
//  README.md - Models Folder
//  InsightHub
//
//  Created by Jani on 12/9/25.
//

/*
 📦 MODELS MAPPA
 
 🎯 Cél:
 Ez a mappa tartalmazza az alkalmazás összes adatmodelljét.
 
 📋 Tartalom:
 
 1. Domain Models / Entities
    - Az alkalmazás üzleti logikájának core adatstruktúrái
    - Például: User, Product, Statistic, Dashboard Item
 
 2. DTOs (Data Transfer Objects)
    - API válaszok dekódolásához használt struktúrák
    - Codable protocol-t implementálnak
    - JSON → Swift struct konverzió
 
 3. View Models (nem @ObservableObject!)
    - Egyszerű struct-ok view megjelenítéshez
    - Például: DashboardCardModel (UI-specifikus reprezentáció)
 
 🏗️ Design Principles:
 
 ✅ Használj struct-ot (value type)
 ✅ Implementálj Codable-t ahol szükséges
 ✅ Használj computed property-ket származtatott adatokhoz
 ✅ Maradj immutable ahol lehet (let > var)
 ✅ Használj Identifiable-t SwiftUI List/ForEach-hez
 
 ❌ Ne tegyél ide UI logikát
 ❌ Ne tegyél ide hálózati hívásokat
 ❌ Ne használj @Published property-ket
 
 📚 Példa model struktúra:
 
 ```swift
 struct User: Codable, Identifiable {
     let id: Int
     let name: String
     let email: String
     let company: Company?
     
     // Computed property példa
     var displayName: String {
         name.isEmpty ? email : name
     }
 }
 
 struct Company: Codable {
     let name: String
     let catchPhrase: String?
 }
 ```
 
 🔗 Kapcsolat más rétegekkel:
 
 Models ← → Services (Services használják a Model-eket)
 Models ← → ViewModels (ViewModels transzformálják UI-hoz)
 Models ← → Networking (Networking dekódolja JSON-t Model-ekbe)
 
 ⚡ Swift Concurrency:
 
 - A Model struktúrák automatikusan Sendable-ek (value types)
 - Biztonságosan átadhatók actor-ok és task-ok között
 - Nincsen shared mutable state, így nincsen data race veszély
 */

//
//  DashboardData.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Dashboard Data
/// Egységes dashboard adat modell
/// Aggregálja a három különböző API endpoint válaszát egyetlen struktúrába
/// Ez kerül a ViewModel-be és a View-ba
struct DashboardData: Sendable {
    
    // MARK: - Properties
    
    /// Felhasználók listája
    let users: [User]
    
    /// Termékek listája
    let products: [Product]
    
    /// Statisztikák listája
    let statistics: [Statistic]
    
    /// Mikor lett lekérve az adat
    let timestamp: Date
    
    // MARK: - Computed Properties
    
    /// Összes elem száma (debug célra)
    var totalItemCount: Int {
        users.count + products.count + statistics.count
    }
    
    /// Van-e bármilyen adat
    var isEmpty: Bool {
        users.isEmpty && products.isEmpty && statistics.isEmpty
    }
    
    /// Dashboard összesítő string (debug célra)
    var summary: String {
        """
        Dashboard Data:
        - Users: \(users.count)
        - Products: \(products.count)
        - Statistics: \(statistics.count)
        - Total: \(totalItemCount) items
        - Timestamp: \(timestamp)
        """
    }
    
    // MARK: - Initialization
    
    /// Designated initializer
    init(
        users: [User],
        products: [Product],
        statistics: [Statistic],
        timestamp: Date = Date()
    ) {
        self.users = users
        self.products = products
        self.statistics = statistics
        self.timestamp = timestamp
    }
    
    /// Empty state initializer
    /// Használat: Kezdeti állapot, vagy amikor minden üres
    static var empty: DashboardData {
        DashboardData(
            users: [],
            products: [],
            statistics: [],
            timestamp: Date()
        )
    }
}

// MARK: - Architecture Notes
/*
 📊 DashboardData Design Decisions:
 
 1️⃣  Miért külön DashboardData modell?
 
 ✅ Aggregáció:
    - Három különböző API response egy helyen
    - Atomi update: vagy minden frissül, vagy semmi
    - Type-safe: nem lehet partial state
 
 ✅ Cache-elhetőség:
    - Egyetlen objektum cache-elése könnyebb
    - Timestamp: tudod mikor érvényes
    - Teljes dashboard state egy helyen
 
 ✅ Testing:
    - Mock data könnyű: DashboardData.empty
    - Fixture creation egyszerű
    - Integration test-ekhez jó
 
 
 2️⃣  Sendable Compliance:
 
 struct DashboardData: Sendable {
     // Minden property Sendable
     let users: [User]        // [User] is Sendable
     let products: [Product]  // [Product] is Sendable
     ...
 }
 
 Miért fontos?
 - Biztonságosan átadható Task-ok között
 - Biztonságosan átadható Actor-ok között
 - Swift Concurrency requirement
 - Compile-time safety
 
 
 3️⃣  Immutability:
 
 let users: [User]  // nem var!
 
 Előnyök:
 - Thread-safe
 - Predictable state
 - Value semantics
 - SwiftUI observation-höz jó
 
 
 4️⃣  Timestamp Property:
 
 let timestamp: Date
 
 Miért?
 - Cache invalidation: tudod mikor régi az adat
 - Refresh logic: X percenként frissítsd
 - Debug: látod mikor volt utolsó fetch
 - Audit trail: user láthatja "Frissítve: 5 perce"
 
 
 🎯 Használat példa:
 
 // Repository fetch:
 let dashboardData = try await repository.fetchAllData()
 
 // ViewModel state update:
 self.dashboardData = dashboardData
 
 // View rendering:
 ForEach(viewModel.dashboardData.users) { user in
     UserRow(user: user)
 }
 
 
 💡 Alternative Design: Separate Properties
 
 // Ezt NEM csináljuk:
 class ViewModel {
     @Published var users: [User] = []
     @Published var products: [Product] = []
     @Published var statistics: [Statistic] = []
 }
 
 Probléma:
 - Három külön update = három SwiftUI re-render
 - Lehet partial state (users loaded, de products még nem)
 - Nehezebb cache-elni
 - Több boilerplate
 
 // Ezt csináljuk:
 class ViewModel {
     @Published var dashboardData: DashboardData = .empty
 }
 
 Előnyök:
 - Egy update = egy re-render
 - Atomi state update
 - Könnyű cache-elni
 - Clean code
 
 
 🔗 Adatfolyam:
 
 API Service (3 endpoint párhuzamosan)
            ↓
 Repository (TaskGroup aggregáció)
            ↓
 DashboardData (egységes modell)
            ↓
 ViewModel (@Published property)
            ↓
 View (ForEach, List, Grid)
 */

// MARK: - Mock Data
extension DashboardData {
    /// Mock dashboard data teszteléshez és preview-hoz
    static func mock(
        userCount: Int = 5,
        productCount: Int = 5,
        statisticCount: Int = 6
    ) -> DashboardData {
        DashboardData(
            users: User.mockList(count: userCount),
            products: Product.mockList(count: productCount),
            statistics: Statistic.mockList(count: statisticCount),
            timestamp: Date()
        )
    }
}

// MARK: - Preview Support
#if DEBUG
extension DashboardData {
    /// Előre definiált dashboard data preview-khoz
    static let preview = DashboardData(
        users: [.preview1, .preview2, .preview3],
        products: [.preview1, .preview2, .preview3],
        statistics: [.preview1, .preview2, .preview3],
        timestamp: Date()
    )
    
    /// Nagy adathalmaz preview
    static let previewLarge = DashboardData.mock(
        userCount: 20,
        productCount: 30,
        statisticCount: 12
    )
}
#endif

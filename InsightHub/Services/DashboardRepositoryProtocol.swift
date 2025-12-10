//
//  DashboardRepositoryProtocol.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Dashboard Repository Protocol
/// Protocol definition a DashboardRepository számára
/// **Miért Protocol?**
/// - Dependency Injection: ViewModel függ absztrakciótól, nem konkréttól
/// - Tesztelhetőség: Mock repository könnyen létrehozható
/// - Flexibility: Több implementáció (Network, Offline, Cached)
/// - SOLID: Dependency Inversion Principle
protocol DashboardRepositoryProtocol: Sendable {
    
    /// Dashboard összes adatának lekérése
    /// - Parameter forceRefresh: Ha true, cache mellőzése
    /// - Returns: Aggregált DashboardData
    /// - Throws: NetworkError ha bármely fetch sikertelen
    func fetchAllData(forceRefresh: Bool) async throws -> DashboardData
    
    /// Cache invalidálása
    func invalidateCache() async
}

// MARK: - Protocol Conformance
/// DashboardRepository implementálja a protocol-t
extension DashboardRepository: DashboardRepositoryProtocol {
    // Már implementáltuk a method-okat a DashboardRepository-ban
}

// MARK: - Architecture Notes
/*
 🎯 Protocol-Oriented Design Benefits:
 
 1️⃣  Dependency Inversion (SOLID):
 
 ❌ ROSSZ (Concrete Dependency):
 class ViewModel {
     let repository = DashboardRepository()  // Tight coupling!
 }
 
 ✅ JÓ (Protocol Dependency):
 class ViewModel {
     let repository: DashboardRepositoryProtocol  // Loose coupling!
 }
 
 
 2️⃣  Tesztelhetőség:
 
 // Production:
 let viewModel = DashboardViewModel(
     repository: DashboardRepository()
 )
 
 // Testing:
 let mockRepo = MockDashboardRepository()
 let viewModel = DashboardViewModel(
     repository: mockRepo
 )
 
 
 3️⃣  Flexibility:
 
 // Network repository:
 let networkRepo: DashboardRepositoryProtocol = DashboardRepository()
 
 // Offline repository:
 let offlineRepo: DashboardRepositoryProtocol = OfflineDashboardRepository()
 
 // Cached repository:
 let cachedRepo: DashboardRepositoryProtocol = CachedDashboardRepository()
 
 // ViewModel nem tudja és nem is érdekli melyik!
 
 
 4️⃣  Sendable Requirement:
 
 protocol DashboardRepositoryProtocol: Sendable { ... }
 
 Miért?
 - Repository actor
 - ViewModel @MainActor
 - Sendable biztosítja a thread-safe crossing-et
 
 
 🧪 Mock Repository Example:
 
 class MockDashboardRepository: DashboardRepositoryProtocol {
     var mockData: DashboardData = .empty
     var shouldThrowError = false
     
     func fetchAllData(forceRefresh: Bool) async throws -> DashboardData {
         if shouldThrowError {
             throw NetworkError.serverUnavailable
         }
         return mockData
     }
     
     func invalidateCache() async {
         // No-op for mock
     }
 }
 
 // Test:
 let mock = MockDashboardRepository()
 mock.mockData = .preview
 let viewModel = DashboardViewModel(repository: mock)
 await viewModel.loadData()
 XCTAssertEqual(viewModel.dashboardData, .preview)
 
 
 💡 Best Practice:
 
 - Minden service-hez protocol
 - Protocol = "contract" (interface)
 - Concrete class = implementation
 - ViewModel függ protocol-tól, nem concrete-tól
 
 
 🔗 Dependency Injection Patterns:
 
 1. Constructor Injection (ezt használjuk):
    init(repository: DashboardRepositoryProtocol)
 
 2. Property Injection:
    var repository: DashboardRepositoryProtocol
 
 3. Method Injection:
    func load(using repository: DashboardRepositoryProtocol)
 
 Constructor injection a legjobb:
 - Dependencies explicit
 - Immutable (let)
 - Clear requirements
 */

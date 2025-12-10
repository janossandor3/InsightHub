//
//  MockDashboardRepository.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Mock Dashboard Repository
/// Mock implementáció teszteléshez és preview-khoz
/// **Használat:**
/// - Unit testing: Determinisztikus adatok
/// - SwiftUI Previews: Gyors adatbetöltés
/// - Development: Nincs valós API hívás
actor MockDashboardRepository: DashboardRepositoryProtocol {
    
    // MARK: - Mock Configuration
    
    /// Mock adat amit visszaadunk
    var mockData: DashboardData
    
    /// Hibát dobjon-e a fetch
    var shouldThrowError: Bool
    
    /// Milyen hibát dobjon
    var errorToThrow: Error
    
    /// Késleltetés szimulációja (milliszekundumban)
    var simulatedDelay: UInt64
    
    // MARK: - Initialization
    
    init(
        mockData: DashboardData = .empty,
        shouldThrowError: Bool = false,
        errorToThrow: Error = NetworkError.serverUnavailable,
        simulatedDelay: UInt64 = 0
    ) {
        self.mockData = mockData
        self.shouldThrowError = shouldThrowError
        self.errorToThrow = errorToThrow
        self.simulatedDelay = simulatedDelay
        print("🧪 MockDashboardRepository initialized")
    }
    
    // MARK: - Protocol Implementation
    
    func fetchAllData(forceRefresh: Bool) async throws -> DashboardData {
        print("🧪 [MockRepo] fetchAllData called (forceRefresh: \(forceRefresh))")
        
        // Késleltetés szimuláció ha be van állítva
        if simulatedDelay > 0 {
            try await Task.sleep(nanoseconds: simulatedDelay * 1_000_000)
        }
        
        // Error szimuláció
        if shouldThrowError {
            print("❌ [MockRepo] Throwing simulated error")
            throw errorToThrow
        }
        
        print("✅ [MockRepo] Returning mock data")
        return mockData
    }
    
    func invalidateCache() async {
        print("🗑️ [MockRepo] Cache invalidated (no-op)")
    }
}

// MARK: - Convenience Factory Methods
extension MockDashboardRepository {
    
    /// Success scenario: Töltött adatokkal
    static func withData() -> MockDashboardRepository {
        MockDashboardRepository(
            mockData: .preview,
            shouldThrowError: false
        )
    }
    
    /// Error scenario: Hiba dobással
    static func withError() -> MockDashboardRepository {
        MockDashboardRepository(
            mockData: .empty,
            shouldThrowError: true,
            errorToThrow: NetworkError.serverUnavailable
        )
    }
    
    /// Slow scenario: Késleltetéssel
    static func withDelay(milliseconds: UInt64) -> MockDashboardRepository {
        MockDashboardRepository(
            mockData: .preview,
            shouldThrowError: false,
            simulatedDelay: milliseconds
        )
    }
    
    /// Empty scenario: Üres adatokkal
    static func withEmptyData() -> MockDashboardRepository {
        MockDashboardRepository(
            mockData: .empty,
            shouldThrowError: false
        )
    }
}

// MARK: - Architecture Notes
/*
 🧪 Mock Repository Pattern:
 
 1️⃣  Tesztelési Előnyök:
 
 // Unit test példa:
 func testLoadDataSuccess() async {
     let mockRepo = MockDashboardRepository.withData()
     let viewModel = DashboardViewModel(repository: mockRepo)
     
     await viewModel.loadData()
     
     XCTAssertFalse(viewModel.isLoading)
     XCTAssertNil(viewModel.errorMessage)
     XCTAssertTrue(viewModel.hasData)
 }
 
 func testLoadDataError() async {
     let mockRepo = MockDashboardRepository.withError()
     let viewModel = DashboardViewModel(repository: mockRepo)
     
     await viewModel.loadData()
     
     XCTAssertFalse(viewModel.isLoading)
     XCTAssertNotNil(viewModel.errorMessage)
     XCTAssertFalse(viewModel.hasData)
 }
 
 
 2️⃣  Preview Használat:
 
 #Preview("Success State") {
     let mockRepo = MockDashboardRepository.withData()
     let viewModel = DashboardViewModel(repository: mockRepo)
     
     return DashboardView()
         .environmentObject(viewModel)
 }
 
 #Preview("Error State") {
     let mockRepo = MockDashboardRepository.withError()
     let viewModel = DashboardViewModel(repository: mockRepo)
     
     return DashboardView()
         .environmentObject(viewModel)
 }
 
 
 3️⃣  Determinisztikus Tesztek:
 
 - Nincs valós network hívás
 - Gyors execution
 - Reproducible results
 - CI/CD friendly
 
 
 4️⃣  Actor Compliance:
 
 actor MockDashboardRepository: DashboardRepositoryProtocol {
     // Actor garantálja: thread-safe mock state
     var mockData: DashboardData
     // Több teszt párhuzamosan futhat biztonságosan
 }
 
 
 💡 Testing Patterns:
 
 A) Success scenario:
 let mock = MockDashboardRepository.withData()
 
 B) Error scenario:
 let mock = MockDashboardRepository.withError()
 
 C) Custom scenario:
 let mock = MockDashboardRepository(
     mockData: customData,
     shouldThrowError: false
 )
 
 D) Slow network simulation:
 let mock = MockDashboardRepository.withDelay(milliseconds: 2000)
 
 
 🔗 Integration:
 
 Production:
 let viewModel = DashboardViewModel()
 // Uses DashboardRepository (real)
 
 Testing:
 let mockRepo = MockDashboardRepository.withData()
 let viewModel = DashboardViewModel(repository: mockRepo)
 // Uses mock
 
 
 ✅ Best Practices:
 
 1. Actor for thread-safety
 2. Factory methods for common scenarios
 3. Configurable behavior (error, delay, data)
 4. Print statements for debugging
 5. Sendable compliance
 */

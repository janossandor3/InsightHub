//
//  DashboardRepository.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - Dashboard Repository
/// Repository pattern implementáció a Dashboard adatok kezelésére
/// Felelősség: Adatok lekérése, aggregálása, cache kezelése
/// Actor: Thread-safe, biztonságos konkurens hozzáférés
actor DashboardRepository {
    
    // MARK: - Dependencies
    
    /// API Service dependency (protocol-based, könnyű mockolni)
    private let apiService: any APIServiceProtocol
    
    // MARK: - Cache
    
    /// In-memory cache a dashboard adatokhoz
    /// Optional: lehet nincs még adat
    private var cachedData: DashboardData?
    
    /// Cache timeout másodpercekben
    /// Ha ennél régebbi az adat, újra le kell tölteni
    private let cacheTimeout: TimeInterval = 300 // 5 perc
    
    // MARK: - Initialization
    
    /// Dependency Injection az init-ben
    /// Default value: MockAPIService.shared (production-ben RealAPIService lesz)
    init(apiService: any APIServiceProtocol = MockAPIService.shared) {
        self.apiService = apiService
        print("🗄️ DashboardRepository initialized")
    }
    
    // MARK: - Public API
    
    /// Dashboard összes adatának lekérése párhuzamosan
    /// Ez a fő metódus, amit a ViewModel fog hívni
    ///
    /// **withThrowingTaskGroup használat:**
    /// - Három API hívás párhuzamosan fut
    /// - Ha bármelyik hibázik, az egész TaskGroup hibával tér vissza
    /// - Structured Concurrency: automatikus cleanup és cancellation
    ///
    /// - Parameters:
    ///   - forceRefresh: Ha true, ignorálja a cache-t és mindig tölt újat
    /// - Returns: DashboardData - aggregált adatok
    /// - Throws: NetworkError ha bármely API hívás sikertelen
    func fetchAllData(forceRefresh: Bool = false) async throws -> DashboardData {
        print("📊 [Repository] Fetching all dashboard data (forceRefresh: \(forceRefresh))...")
        
        // 1. Cache check (ha nem force refresh)
        if !forceRefresh, let cached = cachedData, isCacheValid(cached) {
            print("✅ [Repository] Returning cached data")
            return cached
        }
        
        // 2. Párhuzamos adatlekérés withThrowingTaskGroup-pal
        let dashboardData = try await fetchDataWithTaskGroup()
        
        // 3. Cache update
        cachedData = dashboardData
        
        print("✅ [Repository] All data fetched successfully")
        print("   → Users: \(dashboardData.users.count)")
        print("   → Products: \(dashboardData.products.count)")
        print("   → Statistics: \(dashboardData.statistics.count)")
        
        return dashboardData
    }
    
    /// Cache invalidálása
    /// Használat: User explicit refresh-t kért, kijelentkezés, stb.
    func invalidateCache() {
        print("🗑️ [Repository] Cache invalidated")
        cachedData = nil
    }
    
    // MARK: - Private Methods
    
    /// Párhuzamos adatlekérés withThrowingTaskGroup használatával
    /// Ez a Structured Concurrency egyik legfontosabb eszköze!
    private func fetchDataWithTaskGroup() async throws -> DashboardData {
        
        // withThrowingTaskGroup létrehoz egy task group-ot
        // Ebben a group-ban minden child task párhuzamosan fut
        // Ha bármelyik hibázik (throw), az egész group hibával tér vissza
        
        return try await withThrowingTaskGroup(
            of: DashboardDataPart.self  // Child task-ok visszatérési típusa
        ) { group in
            
            // ═══════════════════════════════════════════════════════
            // CHILD TASK 1: Users lekérése
            // ═══════════════════════════════════════════════════════
            group.addTask {
                print("   🔵 [TaskGroup] Starting users fetch...")
                let users = try await self.apiService.fetchUsers()
                print("   ✅ [TaskGroup] Users fetched: \(users.count)")
                return .users(users)
            }
            
            // ═══════════════════════════════════════════════════════
            // CHILD TASK 2: Products lekérése
            // ═══════════════════════════════════════════════════════
            group.addTask {
                print("   🔵 [TaskGroup] Starting products fetch...")
                let products = try await self.apiService.fetchProducts()
                print("   ✅ [TaskGroup] Products fetched: \(products.count)")
                return .products(products)
            }
            
            // ═══════════════════════════════════════════════════════
            // CHILD TASK 3: Statistics lekérése
            // ═══════════════════════════════════════════════════════
            group.addTask {
                print("   🔵 [TaskGroup] Starting statistics fetch...")
                let statistics = try await self.apiService.fetchStatistics()
                print("   ✅ [TaskGroup] Statistics fetched: \(statistics.count)")
                return .statistics(statistics)
            }
            
            // ═══════════════════════════════════════════════════════
            // RESULT AGGREGATION: Eredmények összegyűjtése
            // ═══════════════════════════════════════════════════════
            
            var users: [User] = []
            var products: [Product] = []
            var statistics: [Statistic] = []
            
            // for await: async szekvenciát iterál
            // Ahogy egy-egy child task befejeződik, feldolgozzuk az eredményt
            // A sorrend NEM garantált! (párhuzamos végrehajtás)
            for try await result in group {
                switch result {
                case .users(let fetchedUsers):
                    users = fetchedUsers
                    
                case .products(let fetchedProducts):
                    products = fetchedProducts
                    
                case .statistics(let fetchedStatistics):
                    statistics = fetchedStatistics
                }
            }
            
            // ═══════════════════════════════════════════════════════
            // FINAL AGGREGATION: DashboardData létrehozása
            // ═══════════════════════════════════════════════════════
            
            return DashboardData(
                users: users,
                products: products,
                statistics: statistics,
                timestamp: Date()
            )
        }
    }
    
    /// Cache validáció
    /// Ellenőrzi, hogy a cache még érvényes-e (nem régebbi mint cacheTimeout)
    private func isCacheValid(_ data: DashboardData) -> Bool {
        let age = Date().timeIntervalSince(data.timestamp)
        let isValid = age < cacheTimeout
        
        if !isValid {
            print("⏰ [Repository] Cache expired (age: \(Int(age))s)")
        }
        
        return isValid
    }
}

// MARK: - Dashboard Data Part (Internal Enum)
/// Internal enum a TaskGroup eredmények típusbiztos kezeléséhez
/// Minden child task egy DashboardDataPart-tal tér vissza
private enum DashboardDataPart: Sendable {
    case users([User])
    case products([Product])
    case statistics([Statistic])
}

// MARK: - Architecture Notes
/*
 ╔═══════════════════════════════════════════════════════════════╗
 ║          🎯 withThrowingTaskGroup RÉSZLETES MAGYARÁZAT       ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 
 1️⃣  MI AZ A TaskGroup?
 ═══════════════════════════════════════════════════════════════
 
 TaskGroup = Structured Concurrency eszköz párhuzamos műveletek
 koordinálására
 
 Tulajdonságok:
 ✅ Structured: Van scope (nem "fire and forget")
 ✅ Automatic cleanup: Minden child task cleanup-elődik
 ✅ Cancellation propagation: Parent cancelled → children cancelled
 ✅ Type-safe: Minden child task ugyanazt a típust adja vissza
 
 
 2️⃣  MIÉRT TaskGroup és nem async let?
 ═══════════════════════════════════════════════════════════════
 
 async let (egyszerűbb, kevesebb task-hoz):
 ┌──────────────────────────────────────────┐
 │ async let users = fetchUsers()          │
 │ async let products = fetchProducts()    │
 │ async let stats = fetchStatistics()     │
 │ return (users, products, stats)         │
 └──────────────────────────────────────────┘
 
 Problémák:
 ❌ Csak fix számú task-hoz jó (3 db)
 ❌ Nehéz skálázni (5, 10, N task?)
 ❌ Error handling nehézkes
 
 
 withThrowingTaskGroup (rugalmas, skálázható):
 ┌──────────────────────────────────────────┐
 │ withThrowingTaskGroup { group in        │
 │     group.addTask { await fetch1() }    │
 │     group.addTask { await fetch2() }    │
 │     group.addTask { await fetch3() }    │
 │     // ... N task                       │
 │ }                                        │
 └──────────────────────────────────────────┘
 
 Előnyök:
 ✅ Dinamikus task hozzáadás (loop-ban is)
 ✅ Error handling beépített
 ✅ Progress tracking lehetséges
 ✅ Cancellation támogatás
 
 
 3️⃣  HOGYAN MŰKÖDIK A TaskGroup?
 ═══════════════════════════════════════════════════════════════
 
 Lépésről lépésre:
 
 A) GROUP LÉTREHOZÁSA:
 
 withThrowingTaskGroup(of: ResultType.self) { group in
     // group scope
 }
 
 - of: Child task-ok visszatérési típusa
 - throwing: Ha child task throw-ol, group is throw-ol
 
 
 B) CHILD TASK HOZZÁADÁSA:
 
 group.addTask {
     // async work
     return someResult
 }
 
 - Minden addTask azonnal elindul (párhuzamos)
 - Nem vár a befejezésre
 - Return value: ResultType (amit of:-ban definiáltál)
 
 
 C) EREDMÉNYEK ÖSSZEGYŰJTÉSE:
 
 for try await result in group {
     // process result
 }
 
 - Async sequence: ahogy task-ok befejeznek, iterál
 - Sorrend NEM garantált! (párhuzamos végrehajtás)
 - try: Ha child throw-olt, itt dobja
 
 
 D) AUTOMATIC CLEANUP:
 
 A group scope végén automatikusan:
 - Megvárja az összes child task-ot
 - Ha cancelled, minden child is cancelled
 - Garantálja: nincs "orphan task"
 
 
 4️⃣  IDŐDIAGRAM: Párhuzamos vs Szekvenciális
 ═══════════════════════════════════════════════════════════════
 
 Szekvenciális (lassú):
 ┌─────────────────────────────────────────────────────┐
 │ fetchUsers()     [═══════] 1.5s                     │
 │ fetchProducts()           [═══════] 1.8s            │
 │ fetchStatistics()                  [═══════] 1.2s   │
 │ TOTAL: 1.5 + 1.8 + 1.2 = 4.5s                       │
 └─────────────────────────────────────────────────────┘
 
 Párhuzamos TaskGroup (gyors):
 ┌─────────────────────────────────────────────────────┐
 │ fetchUsers()     [═══════] 1.5s                     │
 │ fetchProducts()  [═══════════] 1.8s                 │
 │ fetchStatistics()[═══════] 1.2s                     │
 │ TOTAL: max(1.5, 1.8, 1.2) = 1.8s                    │
 └─────────────────────────────────────────────────────┘
 
 IDŐNYERESÉG: 4.5s → 1.8s = 2.5x gyorsabb! 🚀
 
 
 5️⃣  ERROR HANDLING
 ═══════════════════════════════════════════════════════════════
 
 Ha BÁRMELYIK child task throw-ol:
 
 ┌──────────────────────────────────────────┐
 │ Task 1: ✅ Success                       │
 │ Task 2: ❌ throw NetworkError.timeout    │
 │ Task 3: ⏸️  Cancelled (automatic)        │
 └──────────────────────────────────────────┘
 
 Result: Egész TaskGroup throw-ol
 
 - Automatikus cancellation: Task 3 leáll
 - Partial results eldobva
 - Error propagation a caller-hez
 
 Használat:
 do {
     let data = try await repository.fetchAllData()
 } catch {
     // Handle error
 }
 
 
 6️⃣  CANCELLATION SUPPORT
 ═══════════════════════════════════════════════════════════════
 
 Ha a parent Task cancelled:
 
 User taps "Back"
      ↓
 SwiftUI cancels .task
      ↓
 Repository Task cancelled
      ↓
 TaskGroup cancelled
      ↓
 All child tasks cancelled
 
 Automatic, guaranteed cleanup! 🎉
 
 
 7️⃣  CACHE STRATÉGIA
 ═══════════════════════════════════════════════════════════════
 
 private var cachedData: DashboardData?
 private let cacheTimeout: TimeInterval = 300 // 5 min
 
 Logika:
 1. Check cache: Van és érvényes? → Return cached
 2. Lejárt vagy nincs? → Fetch new data
 3. Update cache
 4. Return fresh data
 
 Előnyök:
 - Gyorsabb UI (nincs felesleges network)
 - Kevesebb szerver load
 - Offline experience javul
 - Battery life javul
 
 
 8️⃣  ACTOR IZOLÁCIÓS
 ═══════════════════════════════════════════════════════════════
 
 actor DashboardRepository {
     private var cachedData: DashboardData?
     // Automatikusan synchronized
 }
 
 Miért actor?
 - Multiple ViewModels hívhatják egyszerre
 - cachedData mutable state
 - Actor garantálja: nincs data race
 - Compile-time safety
 
 
 🎯 BEST PRACTICES:
 ═══════════════════════════════════════════════════════════════
 
 ✅ DO:
 - Használj TaskGroup sok task párhuzamosításához
 - Használj async let 2-3 független task-hoz
 - Adj vissza Sendable típusokat
 - Kezelj error-okat a caller-ben
 - Cache-elj ahol lehet
 
 ❌ DON'T:
 - Ne használj TaskGroup 1-2 task-hoz (async let jobb)
 - Ne cache-elj mutable state-et
 - Ne felejts el error handling-et
 - Ne használj shared mutable state actor nélkül
 
 
 🔗 ÖSSZEFOGLALÁS:
 ═══════════════════════════════════════════════════════════════
 
 withThrowingTaskGroup:
 ✅ Párhuzamos task végrehajtás
 ✅ Structured Concurrency (scope + cleanup)
 ✅ Automatic cancellation propagation
 ✅ Type-safe error handling
 ✅ Progress tracking lehetőség
 ✅ Skálázható (N task)
 
 Use cases:
 - Párhuzamos API hívások
 - Batch processing
 - Map-reduce operációk
 - Fan-out / fan-in patterns
 */

// MARK: - Protocol Conformance (Optional, Future Use)
/*
 Később protokol-alapú design:
 
 protocol DashboardRepositoryProtocol: Sendable {
     func fetchAllData(forceRefresh: Bool) async throws -> DashboardData
     func invalidateCache() async
 }
 
 extension DashboardRepository: DashboardRepositoryProtocol {}
 
 Előnyök:
 - Dependency Injection
 - Mock repository testing-hez
 - Több implementáció (pl. offline repository)
 */

//
//  README.md - Services Folder
//  InsightHub
//
//  Created by Jani on 12/9/25.
//

/*
 ⚙️ SERVICES MAPPA
 
 🎯 Cél:
 A Services mappa tartalmazza az alkalmazás üzleti logikáját és
 infrastruktúra szolgáltatásait. Itt történik az adatkezelés,
 cache management, és a külső függőségek orchestration-je.
 
 📋 Tartalom:
 
 1. Data Services
    - Adatok lekérése, mentése, szinkronizálása
    - Cache kezelés
    - Több forrásból (network + local) származó adatok koordinálása
 
 2. Infrastructure Services
    - Logging
    - Analytics
    - Configuration
    - Feature flags
 
 3. Repository Pattern (opcionális)
    - Absztrakció a data source-ok felett
    - Könnyű váltás különböző adatforrások között
 
 🏗️ Service Layer Architektúra:
 
 ┌─────────────────────────────────────────┐
 │          ViewModel Layer                │
 │   await dataService.fetchUsers()        │
 └────────────────┬────────────────────────┘
                  │
                  │ Protocol boundary
                  ↓
 ┌─────────────────────────────────────────┐
 │    DataService (actor vagy class)       │
 │                                          │
 │  1. Check cache                          │
 │  2. If miss, call network layer         │
 │  3. Store in cache                       │
 │  4. Return data                          │
 └────────┬────────────────────┬────────────┘
          │                    │
          │                    │
          ↓                    ↓
 ┌──────────────┐    ┌──────────────────┐
 │    Cache     │    │  Network Layer   │
 │   (Actor)    │    │   (APIClient)    │
 └──────────────┘    └──────────────────┘
 
 ⚡ Actor-alapú Thread Safety:
 
 A Services mappában actor-okat használunk thread-safe adatkezelésre:
 
 ```swift
 actor CacheService {
     // Actor automatikusan szinkronizálja a hozzáférést
     private var storage: [String: Any] = [:]
     
     func get<T>(key: String) -> T? {
         storage[key] as? T
     }
     
     func set<T>(key: String, value: T) {
         storage[key] = value
     }
 }
 
 // Használat:
 let cache = CacheService()
 await cache.set(key: "users", value: users)
 let cached: [User]? = await cache.get(key: "users")
 ```
 
 🎯 Service Felelősségei:
 
 ✅ Business Logic
    - Adatfeldolgozás és validáció
    - Üzleti szabályok végrehajtása
    - Adattranszformáció
 
 ✅ Data Orchestration
    - Több adatforrás koordinálása
    - Cache stratégia megvalósítása
    - Offline-first logic
 
 ✅ Error Handling
    - Network hibák kezelése
    - Retry logic
    - Graceful degradation
 
 ❌ NEM a Service felelőssége:
 
 ❌ UI logika és state management (ViewModel dolga)
 ❌ Low-level networking (Networking layer dolga)
 ❌ UI megjelenítés (View dolga)
 
 📚 Példa Service Protocol és Implementáció:
 
 ```swift
 // Protocol - könnyű mockolni teszteléshez
 protocol DataServiceProtocol: Sendable {
     func fetchUsers() async throws -> [User]
     func fetchProducts() async throws -> [Product]
 }
 
 // Actor implementáció - thread-safe
 actor DataService: DataServiceProtocol {
     private let networkClient: APIClient
     private let cacheService: CacheService
     
     init(
         networkClient: APIClient = .shared,
         cacheService: CacheService = .shared
     ) {
         self.networkClient = networkClient
         self.cacheService = cacheService
     }
     
     func fetchUsers() async throws -> [User] {
         // 1. Check cache
         if let cached: [User] = await cacheService.get(key: "users") {
             return cached
         }
         
         // 2. Fetch from network
         let users = try await networkClient.request(
             endpoint: .users,
             responseType: [User].self
         )
         
         // 3. Update cache
         await cacheService.set(key: "users", value: users)
         
         // 4. Return data
         return users
     }
 }
 ```
 
 🚀 Structured Concurrency Patterns:
 
 1. Párhuzamos műveletek TaskGroup-pal:
 ```swift
 actor DashboardService {
     func fetchAllDashboardData() async throws -> DashboardData {
         try await withThrowingTaskGroup(
             of: DashboardSection.self
         ) { group in
             group.addTask { try await self.fetchUsersSection() }
             group.addTask { try await self.fetchProductsSection() }
             group.addTask { try await self.fetchStatsSection() }
             
             var sections: [DashboardSection] = []
             for try await section in group {
                 sections.append(section)
             }
             
             return DashboardData(sections: sections)
         }
     }
 }
 ```
 
 2. async let párhuzamos műveletek egyszerű esetben:
 ```swift
 func fetchDashboardData() async throws -> (users: [User], products: [Product]) {
     async let users = fetchUsers()
     async let products = fetchProducts()
     
     return try await (users, products)
 }
 ```
 
 3. Cancellation handling:
 ```swift
 func longRunningOperation() async throws {
     for item in items {
         // Ellenőrzi, hogy a Task cancelled-e
         try Task.checkCancellation()
         
         await processItem(item)
     }
 }
 ```
 
 🧪 Tesztelhetőség:
 
 - Protocol-alapú design
 - Dependency Injection
 - Mock services könnyen létrehozhatók
 - Actor izolációval determinisztikus tesztek
 
 📊 Performance Tips:
 
 - Actor-ok elkerülik a lock-okat és race condition-öket
 - Cache-elés csökkenti a hálózati hívások számát
 - Structured Concurrency biztosítja a task cleanup-ot
 - TaskGroup-pal párhuzamosítható a hálózati hívások
 
 🔗 Kapcsolat más rétegekkel:
 
 ViewModel → Services (async/await protocol calls)
 Services → Networking (API hívások)
 Services → Cache (Actor-based storage)
 Services → Models (data transformation)
 */

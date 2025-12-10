//
//  MockAPIService.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation

// MARK: - MockAPIService
/// Mock API szolgáltatás async/await-tel
/// Szimulálja a valós hálózati hívásokat késleltetéssel
/// Használat: Fejlesztés és tesztelés alatt, később helyettesíthető valós API-val
actor MockAPIService {
    
    // MARK: - Singleton
    /// Shared instance - globálisan elérhető egyetlen példány
    /// Actor izolációval automatikusan thread-safe
    static let shared = MockAPIService()
    
    // MARK: - Configuration
    /// Minimális késleltetés milliszekundumban
    private let minDelay: UInt64 = 1_000 // 1 másodperc
    
    /// Maximális késleltetés milliszekundumban
    private let maxDelay: UInt64 = 2_000 // 2 másodperc
    
    /// Hiba szimuláció valószínűsége (0.0 - 1.0)
    /// 0.0 = soha nem lesz hiba
    /// 0.1 = 10% esély hibára
    /// 1.0 = mindig hiba
    private let errorProbability: Double = 0.0 // Fejlesztéshez 0.0, teszteléshez növeld
    
    // MARK: - Private Init
    /// Private init - csak a shared instance használható
    /// Singleton pattern
    private init() {
        print("🔧 MockAPIService initialized")
    }
    
    // MARK: - Public API Methods
    
    /// Felhasználók lekérése async módon
    /// Szimulálja a hálózati késleltetést
    /// - Returns: User tömb (5-10 elem)
    /// - Throws: NetworkError ha hiba történik
    func fetchUsers() async throws -> [User] {
        // 1. Log a hívásról
        print("🌐 [MockAPI] Fetching users...")
        
        // 2. Késleltetés szimulációja
        try await simulateNetworkDelay()
        
        // 3. Hiba szimuláció (opcionális)
        try simulateRandomError()
        
        // 4. Mock adatok generálása
        let userCount = Int.random(in: 5...10)
        let users = (1...userCount).map { id in
            User(
                id: id,
                name: generateRandomName(),
                email: "user\(id)@insighthub.com",
                company: generateRandomCompany(),
                phone: generateRandomPhone(),
                city: generateRandomCity()
            )
        }
        
        // 5. Log a válaszról
        print("✅ [MockAPI] Fetched \(users.count) users")
        
        return users
    }
    
    /// Termékek lekérése async módon
    /// - Returns: Product tömb (5-10 elem)
    /// - Throws: NetworkError ha hiba történik
    func fetchProducts() async throws -> [Product] {
        print("🌐 [MockAPI] Fetching products...")
        
        try await simulateNetworkDelay()
        try simulateRandomError()
        
        let productCount = Int.random(in: 5...10)
        let products = (1...productCount).map { id in
            Product(
                id: id,
                name: generateRandomProductName(),
                description: generateRandomDescription(),
                price: Double.random(in: 990...99990),
                category: generateRandomCategory(),
                inStock: Bool.random(),
                rating: Double.random(in: 3.5...5.0),
                reviewCount: Int.random(in: 10...1000)
            )
        }
        
        print("✅ [MockAPI] Fetched \(products.count) products")
        
        return products
    }
    
    /// Statisztikák lekérése async módon
    /// - Returns: Statistic tömb (6 elem, minden kategóriából 1)
    /// - Throws: NetworkError ha hiba történik
    func fetchStatistics() async throws -> [Statistic] {
        print("🌐 [MockAPI] Fetching statistics...")
        
        try await simulateNetworkDelay()
        try simulateRandomError()
        
        // Minden kategóriából egy statisztika
        let categories: [StatisticCategory] = [
            .users, .products, .sales, .performance, .engagement, .revenue
        ]
        
        let statistics = categories.enumerated().map { (index, category) in
            Statistic(
                id: "stat-\(index)",
                title: generateStatTitle(for: category),
                value: generateStatValue(for: category),
                unit: generateStatUnit(for: category),
                change: Double.random(in: -25...35),
                period: "vs előző hónap",
                category: category,
                timestamp: Date()
            )
        }
        
        print("✅ [MockAPI] Fetched \(statistics.count) statistics")
        
        return statistics
    }
    
    // MARK: - User Detail Endpoints (async let példához)
    
    /// User post-jainak száma lekérése
    /// **async let pattern:** Párhuzamos fetch-hez
    /// - Parameter userID: User azonosító
    /// - Returns: Post-ok száma
    func fetchUserPostCount(userID: Int) async throws -> Int {
        print("🌐 [MockAPI] Fetching post count for user \(userID)...")
        
        try await simulateNetworkDelay()
        try simulateRandomError()
        
        let count = Int.random(in: 5...50)
        
        print("✅ [MockAPI] User \(userID) has \(count) posts")
        
        return count
    }
    
    /// User comment-jeinek száma lekérése
    /// **async let pattern:** Párhuzamos fetch-hez
    /// - Parameter userID: User azonosító
    /// - Returns: Comment-ek száma
    func fetchUserCommentCount(userID: Int) async throws -> Int {
        print("🌐 [MockAPI] Fetching comment count for user \(userID)...")
        
        try await simulateNetworkDelay()
        try simulateRandomError()
        
        let count = Int.random(in: 10...100)
        
        print("✅ [MockAPI] User \(userID) has \(count) comments")
        
        return count
    }
    
    /// User aktivitási score lekérése
    /// **async let pattern:** Párhuzamos fetch-hez
    /// - Parameter userID: User azonosító
    /// - Returns: Aktivitási score (0-100)
    func fetchUserActivityScore(userID: Int) async throws -> Double {
        print("🌐 [MockAPI] Fetching activity score for user \(userID)...")
        
        try await simulateNetworkDelay()
        try simulateRandomError()
        
        let score = Double.random(in: 0...100)
        
        print("✅ [MockAPI] User \(userID) activity score: \(String(format: "%.1f", score))")
        
        return score
    }
    
    // MARK: - Network Simulation Helpers
    
    /// Hálózati késleltetés szimulációja
    /// Használ random delay-t a min és max között
    /// Task.sleep használata async késleltetéshez
    private func simulateNetworkDelay() async throws {
        let delayNanoseconds = UInt64.random(in: minDelay...maxDelay) * 1_000_000
        
        // Task.sleep: async suspend point
        // Nem blokkolja a thread-et, csak a Task-ot suspend-eli
        try await Task.sleep(nanoseconds: delayNanoseconds)
    }
    
    /// Random hiba szimuláció
    /// errorProbability alapján dobhat hibát
    private func simulateRandomError() throws {
        guard errorProbability > 0 else { return }
        
        let randomValue = Double.random(in: 0...1)
        if randomValue < errorProbability {
            let errors: [NetworkError] = [
                .timeout,
                .serverUnavailable,
                .noInternetConnection,
                .httpError(statusCode: 500)
            ]
            throw errors.randomElement() ?? .serverUnavailable
        }
    }
    
    // MARK: - Random Data Generators
    
    /// Random név generálása
    private func generateRandomName() -> String {
        let firstNames = ["Kovács", "Nagy", "Szabó", "Tóth", "Horváth", "Kiss", "Molnár"]
        let lastNames = ["János", "Péter", "Anna", "Éva", "Márton", "László", "Katalin"]
        return "\(firstNames.randomElement()!) \(lastNames.randomElement()!)"
    }
    
    /// Random cégnév generálása
    private func generateRandomCompany() -> String {
        let prefixes = ["Tech", "Digital", "Innovation", "Creative", "Smart", "Next"]
        let suffixes = ["Solutions", "Kft.", "Zrt.", "Studio", "Labs", "Group"]
        return "\(prefixes.randomElement()!) \(suffixes.randomElement()!)"
    }
    
    /// Random telefonszám generálása
    private func generateRandomPhone() -> String {
        "+36 \(Int.random(in: 20...30)) \(Int.random(in: 100...999)) \(String(format: "%04d", Int.random(in: 0...9999)))"
    }
    
    /// Random város generálása
    private func generateRandomCity() -> String {
        ["Budapest", "Debrecen", "Szeged", "Miskolc", "Pécs", "Győr", "Nyíregyháza", "Kecskemét"].randomElement()!
    }
    
    /// Random termék név generálása
    private func generateRandomProductName() -> String {
        let adjectives = ["Prémium", "Pro", "Ultra", "Smart", "Eco", "Modern"]
        let nouns = ["Laptop", "Telefon", "Tablet", "Óra", "Fülhallgató", "Töltő", "Kamera"]
        return "\(adjectives.randomElement()!) \(nouns.randomElement()!)"
    }
    
    /// Random leírás generálása
    private func generateRandomDescription() -> String {
        let descriptions = [
            "Kiváló minőségű termék innovatív technológiával. Megbízható és tartós.",
            "Modern design és magas teljesítmény találkozása. Tökéletes választás.",
            "Környezetbarát anyagokból készült prémium termék. Hosszú élettartam.",
            "Professzionális felhasználóknak tervezett csúcstechnológia.",
            "Elegáns megjelenés és kiváló funkcionalitás egy csomagban."
        ]
        return descriptions.randomElement()!
    }
    
    /// Random kategória generálása
    private func generateRandomCategory() -> String {
        ["Elektronika", "Ruházat", "Otthon", "Sport", "Könyv", "Játék"].randomElement()!
    }
    
    /// Statisztika cím generálása kategória alapján
    private func generateStatTitle(for category: StatisticCategory) -> String {
        switch category {
        case .users:
            return "Aktív Felhasználók"
        case .products:
            return "Elérhető Termékek"
        case .sales:
            return "Havi Eladások"
        case .performance:
            return "Átlagos Válaszidő"
        case .engagement:
            return "Felhasználói Aktivitás"
        case .revenue:
            return "Havi Bevétel"
        }
    }
    
    /// Statisztika érték generálása kategória alapján
    private func generateStatValue(for category: StatisticCategory) -> Double {
        switch category {
        case .users:
            return Double.random(in: 1000...50000)
        case .products:
            return Double.random(in: 100...5000)
        case .sales:
            return Double.random(in: 500...10000)
        case .performance:
            return Double.random(in: 50...500)
        case .engagement:
            return Double.random(in: 60...95)
        case .revenue:
            return Double.random(in: 100000...5000000)
        }
    }
    
    /// Statisztika mértékegység generálása
    private func generateStatUnit(for category: StatisticCategory) -> String {
        switch category {
        case .users:
            return "fő"
        case .products:
            return "db"
        case .sales:
            return "db"
        case .performance:
            return "ms"
        case .engagement:
            return "%"
        case .revenue:
            return "Ft"
        }
    }
}

// MARK: - Architecture Notes
/*
 🎭 Actor vs Class vs Struct:
 
 🌟 Actor (ezt használjuk):
    ✅ Automatikus thread-safety
    ✅ Data race protection
    ✅ Async context isolation
    ✅ Sendable compliance
    
    Minden property és method hozzáférés automatikusan
    async await-tel van védve, így nem lehet data race.
 
 ❌ Class (ne használd concurrency-hez):
    - Manual locking kell (NSLock, DispatchQueue)
    - Race condition veszély
    - Nehéz debugolni
 
 ❌ Struct (API service-hez nem megfelelő):
    - Nincs shared state management
    - Singleton pattern nem működik
 
 🚀 Async/Await Benefits:
 
 1. Task.sleep() vs Thread.sleep():
    ✅ Task.sleep: suspend a Task-ot, nem a thread-et
    ✅ Thread továbbra is dolgozhat más Task-okon
    ✅ Efficient resource használat
    
    ❌ Thread.sleep: blokkolja a teljes thread-et
    ❌ Pazarló, rossz performance
 
 2. Structured Concurrency:
    - Minden async függvény visszaadja a vezérlést
    - Nem blokkolja a UI thread-et
    - Automatic cancellation support
 
 3. Type Safety:
    - throws NetworkError
    - Compiler ellenőrzi a try await használatot
    - Nem lehet elfelejteni a hibakezelést
 
 💡 Singleton Pattern:
 
 static let shared = MockAPIService()
 private init() {}
 
 Miért?
 - Egyetlen példány az egész app-ban
 - Központi konfiguráció (delay, error rate)
 - Cache-elés később (actor state)
 
 🎯 Mock vs Real API Service:
 
 Mock (most):
 - Nincs valós hálózati hívás
 - Generált dummy adatok
 - Gyors fejlesztés
 - Offline működés
 
 Real (később):
 - URLSession.data() használata
 - Valós API endpoint-ok
 - JSON parsing
 - Error handling
 
 Átállás: Csak az init-et és a fetch method-okat kell módosítani!
 A ViewModels és UI nem változik!
 
 🔧 Configuration Properties:
 
 - minDelay / maxDelay: Hálózati sebesség szimulálása
 - errorProbability: Hiba esetén kezelés tesztelése
 - Később: cache TTL, retry config, stb.
 
 🧪 Testing:
 
 // Fast mock testing:
 let service = MockAPIService()
 service.minDelay = 0
 service.maxDelay = 0
 
 // Error testing:
 service.errorProbability = 1.0
 
 📊 Logging:
 
 print() használata debug célra:
 - Látod a network hívásokat
 - Timing információ
 - Error tracking
 
 Production-ben: OSLog vagy analytics service
 */

// MARK: - Protocol Definition
/// API Service protocol - könnyű váltás Mock és Real között
/// Sendable: biztonságosan használható async környezetben
protocol APIServiceProtocol: Sendable {
    func fetchUsers() async throws -> [User]
    func fetchProducts() async throws -> [Product]
    func fetchStatistics() async throws -> [Statistic]
}

// MARK: - Protocol Conformance
extension MockAPIService: APIServiceProtocol {
    // Már implementáltuk a protocol method-okat fent
}

// MARK: - Future: Real API Service
/*
 Később így fog kinézni a valós implementáció:
 
 actor RealAPIService: APIServiceProtocol {
     static let shared = RealAPIService()
     private let urlSession: URLSession
     
     private init() {
         let config = URLSessionConfiguration.default
         config.timeoutIntervalForRequest = 30
         self.urlSession = URLSession(configuration: config)
     }
     
     func fetchUsers() async throws -> [User] {
         let request = try Endpoint.users.asURLRequest()
         let (data, response) = try await urlSession.data(for: request)
         try NetworkError.validateResponse(response)
         return try JSONDecoder().decode([User].self, from: data)
     }
     
     // ... ugyanígy a többi endpoint
 }
 
 // ViewModel-ben:
 let service: any APIServiceProtocol = MockAPIService.shared
 // vagy
 let service: any APIServiceProtocol = RealAPIService.shared
 
 // Dependency Injection-nel később:
 init(apiService: any APIServiceProtocol = MockAPIService.shared) {
     self.apiService = apiService
 }
 */

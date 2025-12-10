//
//  MockAPIServiceTests.swift
//  InsightHub - Mock API Service Playground
//
//  Created by Jani on 12/10/25.
//

import SwiftUI

// MARK: - API Test View
/// Teszt képernyő a MockAPIService kipróbálásához
/// Használat: Próbáld ki a három endpoint-ot
struct MockAPIServiceTestView: View {
    
    // MARK: - State
    @State private var isLoadingUsers = false
    @State private var isLoadingProducts = false
    @State private var isLoadingStatistics = false
    
    @State private var users: [User] = []
    @State private var products: [Product] = []
    @State private var statistics: [Statistic] = []
    
    @State private var errorMessage: String?
    
    // MARK: - Service
    private let apiService = MockAPIService.shared
    
    // MARK: - Body
    var body: some View {
        NavigationStack {
            List {
                // MARK: Users Section
                Section("Users (\(users.count))") {
                    if isLoadingUsers {
                        ProgressView("Betöltés...")
                    } else if users.isEmpty {
                        Text("Még nincs adat")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(users) { user in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.name)
                                    .font(.headline)
                                Text(user.email)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    
                    Button("Fetch Users") {
                        Task {
                            await fetchUsers()
                        }
                    }
                    .disabled(isLoadingUsers)
                }
                
                // MARK: Products Section
                Section("Products (\(products.count))") {
                    if isLoadingProducts {
                        ProgressView("Betöltés...")
                    } else if products.isEmpty {
                        Text("Még nincs adat")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(products) { product in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(product.name)
                                    .font(.headline)
                                Text(product.formattedPrice)
                                    .font(.subheadline)
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                    
                    Button("Fetch Products") {
                        Task {
                            await fetchProducts()
                        }
                    }
                    .disabled(isLoadingProducts)
                }
                
                // MARK: Statistics Section
                Section("Statistics (\(statistics.count))") {
                    if isLoadingStatistics {
                        ProgressView("Betöltés...")
                    } else if statistics.isEmpty {
                        Text("Még nincs adat")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(statistics) { stat in
                            HStack {
                                Image(systemName: stat.category.iconName)
                                    .foregroundStyle(.blue)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(stat.title)
                                        .font(.headline)
                                    Text(stat.formattedValue)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                if let change = stat.formattedChange {
                                    Text(change)
                                        .font(.caption)
                                        .foregroundStyle(stat.isPositiveChange ? .green : .red)
                                }
                            }
                        }
                    }
                    
                    Button("Fetch Statistics") {
                        Task {
                            await fetchStatistics()
                        }
                    }
                    .disabled(isLoadingStatistics)
                }
                
                // MARK: All Data Section
                Section {
                    Button("Fetch All Data") {
                        Task {
                            await fetchAllData()
                        }
                    }
                    .disabled(isLoadingUsers || isLoadingProducts || isLoadingStatistics)
                }
            }
            .navigationTitle("Mock API Test")
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                if let errorMessage {
                    Text(errorMessage)
                }
            }
        }
    }
    
    // MARK: - API Methods
    
    /// Users lekérése async módon
    /// Figyeld a console-t: látod a log-okat és a késleltetést!
    @MainActor
    private func fetchUsers() async {
        isLoadingUsers = true
        errorMessage = nil
        
        do {
            print("🔵 [Test] Starting fetchUsers...")
            let startTime = Date()
            
            users = try await apiService.fetchUsers()
            
            let duration = Date().timeIntervalSince(startTime)
            print("✅ [Test] Fetched users in \(String(format: "%.2f", duration))s")
            
        } catch {
            errorMessage = error.localizedDescription
            print("❌ [Test] Error: \(error)")
        }
        
        isLoadingUsers = false
    }
    
    /// Products lekérése
    @MainActor
    private func fetchProducts() async {
        isLoadingProducts = true
        errorMessage = nil
        
        do {
            print("🔵 [Test] Starting fetchProducts...")
            products = try await apiService.fetchProducts()
            print("✅ [Test] Fetched products")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ [Test] Error: \(error)")
        }
        
        isLoadingProducts = false
    }
    
    /// Statistics lekérése
    @MainActor
    private func fetchStatistics() async {
        isLoadingStatistics = true
        errorMessage = nil
        
        do {
            print("🔵 [Test] Starting fetchStatistics...")
            statistics = try await apiService.fetchStatistics()
            print("✅ [Test] Fetched statistics")
        } catch {
            errorMessage = error.localizedDescription
            print("❌ [Test] Error: \(error)")
        }
        
        isLoadingStatistics = false
    }
    
    /// Minden adat lekérése párhuzamosan
    /// Ez már egy mini preview a TaskGroup használatához!
    @MainActor
    private func fetchAllData() async {
        isLoadingUsers = true
        isLoadingProducts = true
        isLoadingStatistics = true
        errorMessage = nil
        
        print("🔵 [Test] Starting fetchAllData (parallel)...")
        let startTime = Date()
        
        // Async let - párhuzamos végrehajtás
        async let fetchedUsers = apiService.fetchUsers()
        async let fetchedProducts = apiService.fetchProducts()
        async let fetchedStatistics = apiService.fetchStatistics()
        
        do {
            // Várunk mindhárom eredményre
            (users, products, statistics) = try await (fetchedUsers, fetchedProducts, fetchedStatistics)
            
            let duration = Date().timeIntervalSince(startTime)
            print("✅ [Test] Fetched all data in \(String(format: "%.2f", duration))s")
            print("   → Users: \(users.count), Products: \(products.count), Statistics: \(statistics.count)")
            
        } catch {
            errorMessage = error.localizedDescription
            print("❌ [Test] Error: \(error)")
        }
        
        isLoadingUsers = false
        isLoadingProducts = false
        isLoadingStatistics = false
    }
}

// MARK: - Architecture Notes
/*
 🧪 MockAPIServiceTestView Tanulási Pontok:
 
 1️⃣  @MainActor funkciókon:
 
 @MainActor
 private func fetchUsers() async { ... }
 
 Miért?
 - UI frissítés (users = ...) a Main thread-en kell
 - @MainActor garantálja ezt
 - Biztonságos UI update
 
 
 2️⃣  Task használat View-ban:
 
 Button("Fetch") {
     Task {
         await fetchUsers()
     }
 }
 
 Miért Task wrapper?
 - Button action nem async context
 - Task létrehoz async context-et
 - Így hívhatjuk az async függvényt
 
 
 3️⃣  async let párhuzamosság:
 
 async let users = fetchUsers()
 async let products = fetchProducts()
 
 let (u, p) = try await (users, products)
 
 Előnyök:
 - Mindkettő párhuzamosan fut
 - Egyszerű syntax
 - Structured concurrency
 
 Időnyereség példa:
 - Szekvenciális: 1-2s + 1-2s = 2-4s
 - Párhuzamos: max(1-2s, 1-2s) = 1-2s
 
 
 4️⃣  Error handling:
 
 do {
     let data = try await service.fetch()
 } catch {
     errorMessage = error.localizedDescription
 }
 
 - try await kombináció
 - catch blokkban UI state update
 - LocalizedError emberi nyelvű üzenet
 
 
 🎯 Hogyan használd ezt a test view-t:
 
 1. Add hozzá a DashboardView-hoz egy Button-t:
 
    .toolbar {
        NavigationLink("Test API") {
            MockAPIServiceTestView()
        }
    }
 
 2. Futtasd az app-ot
 3. Nyisd meg a Test API képernyőt
 4. Próbáld ki a különböző fetch button-okat
 5. Figyeld a console-t: látod a log-okat!
 6. Figyeld az időzítést: ~1-2 másodperc
 7. Próbáld ki a "Fetch All Data" gombot: látod a párhuzamosságot!
 
 
 📊 Console Output Példa:
 
 🔵 [Test] Starting fetchUsers...
 🌐 [MockAPI] Fetching users...
 ✅ [MockAPI] Fetched 7 users
 ✅ [Test] Fetched users in 1.54s
 
 
 💡 Következő Lépés:
 
 Ez a pattern lesz a DashboardViewModel alapja!
 A ViewModel ugyanígy fogja hívni a service-t,
 de plusz cache-t és state management-et is kap.
 */

// MARK: - Preview
#Preview {
    MockAPIServiceTestView()
}

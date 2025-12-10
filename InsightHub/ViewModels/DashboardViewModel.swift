//
//  DashboardViewModel.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation
import Combine
import SwiftUI

// MARK: - Dashboard ViewModel
/// Dashboard képernyő üzleti logikája és state management-je
/// @MainActor: Minden property és method a Main thread-en fut
/// ObservableObject: SwiftUI automatikusan figyeli a @Published változókat
@MainActor
final class DashboardViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Dashboard adat (users, products, statistics)
    /// @Published: SwiftUI automatikusan re-render-eli a View-t ha változik
    @Published private(set) var dashboardData: DashboardData = .empty
    
    /// Loading state - adatok betöltése folyamatban van-e
    @Published private(set) var isLoading = false
    
    /// Error message - ha hiba történt
    @Published private(set) var errorMessage: String?
    
    /// Last refresh timestamp - debug és "Frissítve: X perce" kijelzéshez
    @Published private(set) var lastRefreshDate: Date?
    
    // MARK: - Dependencies
    
    /// Repository dependency (Protocol-based Dependency Injection)
    /// **Miért Protocol?**
    /// - SOLID: Dependency Inversion Principle
    /// - Tesztelhetőség: Mock repository injection
    /// - Flexibility: Több implementáció lehetséges
    private let repository: any DashboardRepositoryProtocol
    
    // MARK: - Initialization
    
    /// Dependency Injection az init-ben
    /// **Protocol-based:**
    /// - Production: `DashboardRepository()` (default)
    /// - Testing: `MockDashboardRepository()`
    /// - Offline: `OfflineDashboardRepository()`
    ///
    /// **Miért `any DashboardRepositoryProtocol`?**
    /// Swift 5.7+ existential type syntax
    /// - `any` = type-erased protocol
    /// - Actor + Protocol kompatibilitás
    ///
    /// **Automatikus betöltés:**
    /// Init-ben elindítunk egy Task-ot ami meghívja a loadData()-t.
    /// Ez biztosítja, hogy a ViewModel létrejötte után azonnal
    /// elkezdődik az adatok betöltése.
    ///
    /// **Miért Task és nem await?**
    /// - init nem lehet async (Swift limitáció)
    /// - Task létrehoz async context-et
    /// - Non-blocking: init azonnal visszatér
    /// - Background fetch indul
    init(repository: any DashboardRepositoryProtocol = DashboardRepository()) {
        self.repository = repository
        print("🎬 DashboardViewModel initialized")
        
        // Automatikus betöltés indítása
        // Task: async context létrehozása
        // @MainActor miatt a Task is Main thread-en fut
        Task {
            await loadData()
        }
    }
    
    // MARK: - Public Methods
    
    /// Dashboard adatok betöltése
    /// Meghívható: View.onAppear, pull-to-refresh, retry button
    ///
    /// **@MainActor context:**
    /// - Ez a függvény a Main thread-en fut
    /// - UI state update (@Published) biztonságos
    /// - await nem blokkolja a UI-t, csak suspend-eli a Task-ot
    func loadData() async {
        // Guard: Már tölt, ne indítsunk újabb töltést
        guard !isLoading else {
            print("⚠️ [ViewModel] Already loading, skipping...")
            return
        }
        
        print("🔄 [ViewModel] Loading dashboard data...")
        
        // 1. UI State: Loading kezdés
        isLoading = true
        errorMessage = nil
        
        do {
            // 2. Repository hívás: Párhuzamos fetch (TaskGroup)
            // await: suspend point, nem blokkolja a Main thread-et
            let data = try await repository.fetchAllData(forceRefresh: false)
            
            // 3. Success: UI State frissítése
            dashboardData = data
            lastRefreshDate = Date()
            
            print("✅ [ViewModel] Data loaded successfully")
            print("   → Users: \(data.users.count)")
            print("   → Products: \(data.products.count)")
            print("   → Statistics: \(data.statistics.count)")
            
        } catch {
            // 4. Error: UI State frissítése
            errorMessage = (error as? NetworkError)?.errorDescription ?? error.localizedDescription
            
            print("❌ [ViewModel] Error loading data: \(error)")
        }
        
        // 5. UI State: Loading vége (mindig lefut, success vagy error után)
        isLoading = false
    }
    
    /// Refresh: Kényszerített újratöltés (ignorálja a cache-t)
    /// Használat: Pull-to-refresh, explicit refresh button
    func refresh() async {
        print("🔄 [ViewModel] Explicit refresh requested")
        
        isLoading = true
        errorMessage = nil
        
        do {
            // forceRefresh: true → Repository ignorálja a cache-t
            let data = try await repository.fetchAllData(forceRefresh: true)
            
            dashboardData = data
            lastRefreshDate = Date()
            
            print("✅ [ViewModel] Refresh completed")
            
        } catch {
            errorMessage = (error as? NetworkError)?.errorDescription ?? error.localizedDescription
            print("❌ [ViewModel] Refresh error: \(error)")
        }
        
        isLoading = false
    }
    
    /// Retry: Újrapróbálás hiba után
    /// Használat: Error state-ben "Retry" button
    func retry() async {
        print("🔁 [ViewModel] Retry requested")
        await loadData()
    }
    
    /// Clear error: Hibaüzenet eltüntetése
    /// Használat: User dismiss-eli az Alert-et
    func clearError() {
        print("🗑️ [ViewModel] Error cleared")
        errorMessage = nil
    }
    
    // MARK: - Computed Properties
    
    /// Van-e bármilyen adat
    var hasData: Bool {
        !dashboardData.isEmpty
    }
}

// MARK: - Architecture Notes
/*
 ╔═══════════════════════════════════════════════════════════════╗
 ║              🎬 @MainActor RÉSZLETES MAGYARÁZAT              ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 
 1️⃣  MI AZ A @MainActor?
 ═══════════════════════════════════════════════════════════════
 
 @MainActor = Global actor, amely garantálja, hogy
 a kód a Main thread-en fut.
 
 @MainActor
 class ViewModel {
     @Published var data: String = ""
     
     func update() {
         // Garantáltan Main thread-en fut
         self.data = "new value"
     }
 }
 
 Miért fontos?
 - SwiftUI CSAK Main thread-ről frissíthető
 - @Published változók UI update-et triggerelnek
 - @MainActor compiler-time garantálja
 
 
 2️⃣  MIÉRT NEM nonisolated async?
 ═══════════════════════════════════════════════════════════════
 
 // ❌ ROSSZ (nem @MainActor):
 class ViewModel: ObservableObject {
     @Published var data = ""
     
     func update() async {
         // Background thread!
         self.data = "new" // ⚠️ CRASH: UI update off main thread
     }
 }
 
 
 // ✅ JÓ (@MainActor):
 @MainActor
 class ViewModel: ObservableObject {
     @Published var data = ""
     
     func update() async {
         // Main thread!
         self.data = "new" // ✅ Safe UI update
     }
 }
 
 
 3️⃣  @MainActor + async/await KOMBINÁCIÓJA
 ═══════════════════════════════════════════════════════════════
 
 @MainActor
 func loadData() async {
     // Kezdet: Main thread
     
     isLoading = true  // ✅ Main thread: UI frissül
     
     let data = try await repository.fetch()
     // await: suspend point
     // Task suspend-elve, de thread NEM blokkolva
     // Más task-ok futhatnak
     
     // Folytatás: ismét Main thread
     self.data = data  // ✅ Main thread: UI frissül
     
     isLoading = false // ✅ Main thread: UI frissül
 }
 
 Lényeg:
 - await előtt: Main thread
 - await közben: task suspended (nem blokkolja a thread-et!)
 - await után: ismét Main thread
 
 
 4️⃣  MIÉRT ObservableObject?
 ═══════════════════════════════════════════════════════════════
 
 ObservableObject protocol:
 - Jelzi SwiftUI-nak: figyeld ezt az objektumot
 - @Published property-k változása = UI re-render
 - Automatic Combine publisher-ek
 
 Használat View-ban:
 
 struct DashboardView: View {
     @StateObject var viewModel = DashboardViewModel()
     
     var body: some View {
         if viewModel.isLoading {
             ProgressView()
         } else {
             // viewModel.dashboardData változása
             // automatikusan re-render-eli a View-t
         }
     }
 }
 
 
 5️⃣  PRIVATE(SET) PATTERN
 ═══════════════════════════════════════════════════════════════
 
 @Published private(set) var dashboardData: DashboardData = .empty
 
 Miért private(set)?
 - Read: public (View olvashatja)
 - Write: private (csak ViewModel írhatja)
 - Encapsulation: View nem módosíthatja direktben
 
 // View:
 let data = viewModel.dashboardData // ✅ OK: olvasás
 viewModel.dashboardData = .empty   // ❌ Error: írás private
 
 
 6️⃣  ERROR HANDLING PATTERN
 ═══════════════════════════════════════════════════════════════
 
 do {
     let data = try await repository.fetch()
     // Success path
     self.dashboardData = data
     self.errorMessage = nil
     
 } catch {
     // Error path
     self.errorMessage = error.localizedDescription
 }
 
 UI-ban:
 .alert("Error", isPresented: $viewModel.hasError) {
     Button("OK") { viewModel.clearError() }
 } message: {
     Text(viewModel.errorMessage ?? "")
 }
 
 
 7️⃣  STATE MANAGEMENT FLOW
 ═══════════════════════════════════════════════════════════════
 
 User Action (Button tap)
        ↓
 View calls: viewModel.loadData()
        ↓
 ViewModel: isLoading = true
        ↓
 SwiftUI: Re-render (shows ProgressView)
        ↓
 ViewModel: await repository.fetch()
        ↓
 Repository: TaskGroup párhuzamos fetch
        ↓
 ViewModel: dashboardData = result
        ↓
 SwiftUI: Re-render (shows data)
        ↓
 ViewModel: isLoading = false
        ↓
 SwiftUI: Re-render (hides ProgressView)
 
 
 8️⃣  DEPENDENCY INJECTION
 ═══════════════════════════════════════════════════════════════
 
 init(repository: DashboardRepository = DashboardRepository()) {
     self.repository = repository
 }
 
 Előnyök:
 1. Testing:
    let mockRepo = MockRepository()
    let viewModel = ViewModel(repository: mockRepo)
 
 2. Flexibility:
    let offlineRepo = OfflineRepository()
    let viewModel = ViewModel(repository: offlineRepo)
 
 3. Default convenience:
    let viewModel = ViewModel() // használja a default-ot
 
 
 🎯 MVVM PATTERN ÖSSZEFOGLALÁS:
 ═══════════════════════════════════════════════════════════════
 
 Model (DashboardData):
 - Pure data, no logic
 - Codable, Identifiable, Sendable
 
 View (DashboardView):
 - UI megjelenítés
 - User interakciók
 - @StateObject viewModel
 
 ViewModel (DashboardViewModel):
 - UI logika
 - State management
 - @Published properties
 - async business logic
 
 Service (Repository):
 - Data fetching
 - Business rules
 - Actor isolation
 
 
 🔗 KAPCSOLAT:
 ═══════════════════════════════════════════════════════════════
 
 View
  ↕ ObservedObject
 ViewModel (@MainActor)
  ↕ async/await
 Repository (actor)
  ↕ async/await
 API Service (actor)
  ↕ URLSession
 External API
 
 
 ✅ BEST PRACTICES:
 ═══════════════════════════════════════════════════════════════
 
 ✅ @MainActor minden ViewModel-re
 ✅ @Published private(set) encapsulation
 ✅ async method-ok UI logic-hoz
 ✅ Guard: prevent double loading
 ✅ Dependency Injection
 ✅ Error handling minden async operation-höz
 ✅ Computed properties UI-friendly formatáláshoz
 ✅ Clear separation: ViewModel ≠ View
 */

// MARK: - Preview Support
#if DEBUG
extension DashboardViewModel {
    /// Mock ViewModel preview-khoz és testing-hez
    static var preview: DashboardViewModel {
        let viewModel = DashboardViewModel()
        viewModel.dashboardData = .preview
        viewModel.lastRefreshDate = Date()
        return viewModel
    }
    
    /// Loading state preview
    static var previewLoading: DashboardViewModel {
        let viewModel = DashboardViewModel()
        viewModel.isLoading = true
        return viewModel
    }
    
    /// Error state preview
    static var previewError: DashboardViewModel {
        let viewModel = DashboardViewModel()
        viewModel.errorMessage = "Hálózati hiba: A szerver nem elérhető"
        return viewModel
    }
}
#endif

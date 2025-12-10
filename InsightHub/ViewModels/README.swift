//
//  README.md - ViewModels Folder
//  InsightHub
//
//  Created by Jani on 12/9/25.
//

/*
 🎬 VIEWMODELS MAPPA
 
 🎯 Cél:
 A ViewModels mappa tartalmazza az összes @MainActor jelölt,
 @Observable vagy ObservableObject protokollt implementáló osztályt,
 amelyek a SwiftUI View-k üzleti logikáját és state management-jét kezelik.
 
 📋 Tartalom:
 
 1. Feature ViewModels
    - Például: DashboardViewModel, SettingsViewModel
    - Egy-egy képernyő/feature logikáját kezelik
 
 2. Shared ViewModels
    - Több view által közösen használt state management
    - Például: AppStateViewModel, AuthViewModel
 
 🏗️ MVVM Architektúra:
 
 ┌─────────────────────────────────────────┐
 │            SwiftUI View                 │
 │  @StateObject var viewModel             │
 │  Button { viewModel.loadData() }        │
 └────────────────┬────────────────────────┘
                  │
                  │ ObservedObject binding
                  ↓
 ┌─────────────────────────────────────────┐
 │   @MainActor @Observable ViewModel      │
 │   var items: [Item] = []                │
 │   var isLoading = false                 │
 │                                          │
 │   func loadData() async {                │
 │       isLoading = true                   │
 │       items = await service.fetch()     │
 │       isLoading = false                  │
 │   }                                      │
 └────────────────┬────────────────────────┘
                  │
                  │ async/await calls
                  ↓
 ┌─────────────────────────────────────────┐
 │            Service Layer                │
 │   actor DataService { ... }             │
 └─────────────────────────────────────────┘
 
 🎯 ViewModel Felelősségei:
 
 ✅ UI State Management
    - Loading, error, success states
    - Form validation
    - Navigation state
 
 ✅ Business Logic
    - Adattranszformáció (Model → View-friendly format)
    - User input feldolgozás
    - Üzleti szabályok végrehajtása
 
 ✅ Service Orchestration
    - Service-ek hívása async/await-tel
    - Több service koordinálása
    - Error handling és retry logika
 
 ❌ NEM a ViewModel felelőssége:
 
 ❌ UI layout és megjelenés (ez a View dolga)
 ❌ Hálózati hívások implementálása (ez a Service dolga)
 ❌ Raw JSON parsing (ez a Networking réteg dolga)
 
 ⚡ Swift Concurrency a ViewModelben:
 
 1. @MainActor isolation:
    ```swift
    @MainActor
    class DashboardViewModel: ObservableObject {
        // Minden property és metódus a Main thread-en fut
        @Published var items: [Item] = []
        
        func loadData() async {
            // Ez is a Main thread-en fut, de await-tel
            // átadja a vezérlést amíg vár
            let data = await service.fetchData()
            self.items = data // Main thread update, biztonságos
        }
    }
    ```
 
 2. Task kezelés a View-ból:
    ```swift
    .task {
        await viewModel.loadData()
    }
    // Automatikus cancellation amikor a view eltűnik
    ```
 
 3. TaskGroup használat párhuzamos műveletek koordinálására:
    ```swift
    func loadAllData() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.loadUsers() }
            group.addTask { await self.loadProducts() }
            group.addTask { await self.loadStats() }
        }
    }
    ```
 
 📚 Példa ViewModel:
 
 ```swift
 @MainActor
 final class DashboardViewModel: ObservableObject {
     // MARK: - Published Properties
     @Published var items: [DashboardItem] = []
     @Published var isLoading = false
     @Published var errorMessage: String?
     
     // MARK: - Dependencies
     private let dataService: DataServiceProtocol
     
     // MARK: - Initialization
     init(dataService: DataServiceProtocol = DataService()) {
         self.dataService = dataService
     }
     
     // MARK: - Public Methods
     func loadData() async {
         isLoading = true
         errorMessage = nil
         
         do {
             items = try await dataService.fetchDashboardData()
         } catch {
             errorMessage = error.localizedDescription
         }
         
         isLoading = false
     }
 }
 ```
 
 🧪 Tesztelhetőség:
 
 - Dependency Injection az init-ben
 - Protocol-alapú service-ek (könnyű mockolni)
 - @MainActor garantálja a thread safety-t
 - Minden async operation tesztelhető
 
 🔗 Kapcsolat más rétegekkel:
 
 View → ViewModel (ObservedObject binding)
 ViewModel → Services (async/await calls)
 ViewModel → Models (data transformation)
 */

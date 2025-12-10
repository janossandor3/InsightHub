//
//  PROJECT_STRUCTURE.swift
//  InsightHub - Projekt Struktúra Dokumentáció
//
//  Created by Jani on 12/9/25.
//

/*
 
 ╔═══════════════════════════════════════════════════════════════╗
 ║                                                               ║
 ║              🚀 INSIGHTHUB - PROJEKT STRUKTÚRA               ║
 ║                                                               ║
 ║    Valós idejű adatgyűjtő és dashboard alkalmazás            ║
 ║    SwiftUI + MVVM + Structured Concurrency                   ║
 ║                                                               ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 
 📁 TELJES MAPPA STRUKTÚRA:
 ═══════════════════════════════════════════════════════════════
 
 InsightHub/
 │
 ├── 📱 App/
 │   ├── InsightHubApp.swift          # @main - App entry point
 │   └── Info.plist                    # App configuration
 │
 ├── 🎨 Views/                         # SwiftUI Views
 │   ├── RootView.swift                # Root navigation container
 │   ├── DashboardView.swift           # Main dashboard screen
 │   │
 │   ├── iPhone/                       # iPhone-specifikus views
 │   │   └── (később: custom iPhone layouts)
 │   │
 │   ├── iPad/                         # iPad-specifikus views
 │   │   └── (később: grid layouts, split views)
 │   │
 │   └── Shared/                       # Közös komponensek
 │       └── (később: CardView, ChartView, stb.)
 │
 ├── 🎬 ViewModels/                    # @MainActor ViewModels
 │   ├── DashboardViewModel.swift      # Dashboard UI logic
 │   └── (később: további ViewModels)
 │
 ├── ⚙️ Services/                      # Business Logic & Infrastructure
 │   ├── DataService.swift             # Main data orchestration
 │   ├── CacheService.swift            # Actor-based caching
 │   └── (később: Analytics, Logger, stb.)
 │
 ├── 🌐 Networking/                    # Network Layer
 │   ├── APIClient.swift               # Generic HTTP client
 │   ├── Endpoint.swift                # API endpoint definitions
 │   └── NetworkError.swift            # Error types
 │
 ├── 📦 Models/                        # Data Models
 │   ├── User.swift                    # User entity
 │   ├── Product.swift                 # Product entity
 │   ├── Statistic.swift               # Statistics entity
 │   └── DashboardItem.swift           # Dashboard card model
 │
 ├── 🛠️ Utilities/                     # Helpers & Extensions
 │   ├── Extensions/
 │   │   ├── View+Extensions.swift
 │   │   └── Color+Extensions.swift
 │   └── Helpers/
 │       └── DateFormatter+Shared.swift
 │
 ├── 🎨 Resources/                     # Assets & Localization
 │   ├── Assets.xcassets               # Images, colors
 │   └── Localizable.strings           # Translations
 │
 └── 🧪 Tests/                         # Test targets
     ├── InsightHubTests/              # Unit tests
     └── InsightHubUITests/            # UI tests
 
 
 ═══════════════════════════════════════════════════════════════
 🏗️ MVVM + CLEAN ARCHITECTURE RÉTEGEK
 ═══════════════════════════════════════════════════════════════
 
 ┌─────────────────────────────────────────────────────────────┐
 │                     PRESENTATION LAYER                       │
 │                                                               │
 │  ┌──────────────┐         ┌──────────────────────┐          │
 │  │   SwiftUI    │◄────────│   @MainActor         │          │
 │  │   Views      │ observe │   ViewModels         │          │
 │  │              │         │                      │          │
 │  │  - Layout    │         │ - @Published state   │          │
 │  │  - Binding   │         │ - UI logic           │          │
 │  └──────────────┘         │ - Input handling     │          │
 │                           └──────────┬───────────┘          │
 └────────────────────────────────────────┼────────────────────┘
                                          │
                                          │ async/await
                                          │
 ┌────────────────────────────────────────┼────────────────────┐
 │                      DOMAIN LAYER      │                     │
 │                                        ↓                     │
 │                           ┌───────────────────┐             │
 │                           │   Services        │             │
 │                           │   (actor)         │             │
 │                           │                   │             │
 │                           │ - Business logic  │             │
 │                           │ - Orchestration   │             │
 │                           │ - Cache strategy  │             │
 │                           └─────────┬─────────┘             │
 └────────────────────────────────────────┼────────────────────┘
                                          │
                                          │ async/await
                                          │
 ┌────────────────────────────────────────┼────────────────────┐
 │                       DATA LAYER       │                     │
 │                                        ↓                     │
 │  ┌──────────────┐         ┌───────────────────┐            │
 │  │  APIClient   │         │  Cache (actor)    │            │
 │  │              │         │                   │            │
 │  │ - HTTP calls │         │ - In-memory store │            │
 │  │ - JSON decode│         │ - Thread-safe     │            │
 │  └──────────────┘         └───────────────────┘            │
 │         │                                                    │
 │         └────────────► External APIs                        │
 └─────────────────────────────────────────────────────────────┘
 
 
 ═══════════════════════════════════════════════════════════════
 ⚡ SWIFT STRUCTURED CONCURRENCY HASZNÁLAT
 ═══════════════════════════════════════════════════════════════
 
 1️⃣  async/await - Alapvető aszinkron hívások
     ┌──────────────────────────────────────────┐
     │  func loadData() async throws -> Data {  │
     │      let data = try await api.fetch()    │
     │      return data                         │
     │  }                                       │
     └──────────────────────────────────────────┘
 
 2️⃣  @MainActor - UI thread garantálása
     ┌──────────────────────────────────────────┐
     │  @MainActor                              │
     │  class ViewModel: ObservableObject {     │
     │      @Published var items: [Item] = []   │
     │      // Minden property/method Main-en   │
     │  }                                       │
     └──────────────────────────────────────────┘
 
 3️⃣  Actor - Thread-safe state
     ┌──────────────────────────────────────────┐
     │  actor CacheService {                    │
     │      private var cache: [String: Any]    │
     │      // Automatikus synchronization      │
     │  }                                       │
     └──────────────────────────────────────────┘
 
 4️⃣  TaskGroup - Párhuzamos műveletek
     ┌──────────────────────────────────────────┐
     │  await withTaskGroup { group in          │
     │      group.addTask { await loadUsers() } │
     │      group.addTask { await loadStats() } │
     │  }                                       │
     └──────────────────────────────────────────┘
 
 5️⃣  async let - Egyszerű párhuzamosság
     ┌──────────────────────────────────────────┐
     │  async let users = fetchUsers()          │
     │  async let products = fetchProducts()    │
     │  return try await (users, products)      │
     └──────────────────────────────────────────┘
 
 6️⃣  Task - Aszinkron munka indítása
     ┌──────────────────────────────────────────┐
     │  .task {                                 │
     │      await viewModel.loadData()          │
     │  }                                       │
     │  // Auto-cancellation on view disappear │
     └──────────────────────────────────────────┘
 
 7️⃣  Cancellation - Task megszakítás
     ┌──────────────────────────────────────────┐
     │  try Task.checkCancellation()            │
     │  // Throws CancellationError if needed   │
     └──────────────────────────────────────────┘
 
 
 ═══════════════════════════════════════════════════════════════
 📱 PLATFORM-SPECIFIKUS DESIGN
 ═══════════════════════════════════════════════════════════════
 
 iPhone (Compact):                iPad (Regular):
 ┌─────────────────┐             ┌────────────────────────────┐
 │  📊 Dashboard   │             │  📊 Dashboard              │
 ├─────────────────┤             ├────────────────────────────┤
 │  ┌───────────┐  │             │  ┌──────┬──────┬──────┐   │
 │  │  Card 1   │  │             │  │Card 1│Card 2│Card 3│   │
 │  └───────────┘  │             │  └──────┴──────┴──────┘   │
 │  ┌───────────┐  │             │  ┌──────┬──────┬──────┐   │
 │  │  Card 2   │  │             │  │Card 4│Card 5│Card 6│   │
 │  └───────────┘  │             │  └──────┴──────┴──────┘   │
 │  ┌───────────┐  │             │  ┌──────┬──────┬──────┐   │
 │  │  Card 3   │  │             │  │Card 7│Card 8│Card 9│   │
 │  └───────────┘  │             │  └──────┴──────┴──────┘   │
 └─────────────────┘             └────────────────────────────┘
 
 Adaptív layout @Environment(\.horizontalSizeClass) alapján
 
 
 ═══════════════════════════════════════════════════════════════
 🎯 FEJLESZTÉSI ROADMAP
 ═══════════════════════════════════════════════════════════════
 
 ✅ 1. Projekt alapok
     - MVVM struktúra létrehozása
     - Mappa hierarchia felépítése
     - RootView és DashboardView skeleton
 
 ⬜ 2. Models & Networking
     - Data modellek definiálása
     - APIClient implementálása
     - Endpoint definíciók
 
 ⬜ 3. Services & Business Logic
     - DataService actor implementálása
     - CacheService actor implementálása
     - Error handling & retry logic
 
 ⬜ 4. ViewModels
     - DashboardViewModel @MainActor
     - State management (@Published)
     - Structured Concurrency használata
 
 ⬜ 5. UI Implementation
     - Dashboard cards
     - Loading/Error/Empty states
     - Pull-to-refresh
 
 ⬜ 6. Platform Optimization
     - iPhone-specifikus layout
     - iPad grid layout
     - Responsive design
 
 ⬜ 7. Advanced Features
     - TaskGroup párhuzamosság
     - Cancellation kezelés
     - Performance optimization
 
 ⬜ 8. Testing & Polish
     - Unit tests
     - UI tests
     - Error scenarios
 
 
 ═══════════════════════════════════════════════════════════════
 💡 TANULÁSI CÉLOK
 ═══════════════════════════════════════════════════════════════
 
 ✓ MVVM architektúra gyakorlati alkalmazása
 ✓ Swift Structured Concurrency minden aspektusa
 ✓ async/await a teljes app stackben
 ✓ Actor-alapú thread-safe programozás
 ✓ @MainActor UI thread izolációja
 ✓ TaskGroup és async let párhuzamosításhoz
 ✓ Task cancellation és lifecycle management
 ✓ Platform-adaptív UI design
 ✓ Clean Architecture principles
 ✓ Dependency Injection és tesztelhetőség
 
 
 ═══════════════════════════════════════════════════════════════
 📚 FORRÁSOK & API-K
 ═══════════════════════════════════════════════════════════════
 
 Publikus API-k teszteléshez:
 
 1. JSONPlaceholder - https://jsonplaceholder.typicode.com/
    - /users - Felhasználók
    - /posts - Bejegyzések
    - /comments - Kommentek
    - /albums - Albumok
    - /photos - Fotók
    - /todos - Tennivalók
 
 2. DummyJSON - https://dummyjson.com/
    - /products - Termékek
    - /users - Felhasználók
    - /carts - Kosarak
 
 
 ═══════════════════════════════════════════════════════════════
 🚀 KÖVETKEZŐ LÉPÉS
 ═══════════════════════════════════════════════════════════════
 
 Most, hogy a projekt alapstruktúra létrejött, a következő
 lépésben az adatmodelleket és a networking réteget fogjuk
 implementálni.
 
 Készen állsz a folytatásra? 💪
 
 */

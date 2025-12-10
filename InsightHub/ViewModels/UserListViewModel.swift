//
//  UserListViewModel.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import Foundation
import Combine
import SwiftUI

// MARK: - User List ViewModel
/// User lista képernyő üzleti logikája
/// **async let példa:** Részletes user adatok párhuzamos fetch-elése
@MainActor
final class UserListViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// User lista
    @Published private(set) var users: [User] = []
    
    /// Loading state
    @Published private(set) var isLoading = false
    
    /// Error message
    @Published private(set) var errorMessage: String?
    
    /// Részletes user info (async let fetch eredménye)
    @Published private(set) var selectedUserDetail: UserDetailInfo?
    
    /// Detail loading state
    @Published private(set) var isLoadingDetail = false
    
    // MARK: - Dependencies
    
    private let apiService: MockAPIService
    
    // MARK: - Initialization
    
    init(apiService: MockAPIService = .shared) {
        self.apiService = apiService
        print("👥 UserListViewModel initialized")
        
        // Automatikus betöltés
        Task {
            await loadUsers()
        }
    }
    
    // MARK: - Public Methods
    
    /// User lista betöltése
    func loadUsers() async {
        guard !isLoading else { return }
        
        print("🔄 [UserListVM] Loading users...")
        
        isLoading = true
        errorMessage = nil
        
        do {
            users = try await apiService.fetchUsers()
            print("✅ [UserListVM] Loaded \(users.count) users")
        } catch {
            errorMessage = (error as? NetworkError)?.errorDescription ?? error.localizedDescription
            print("❌ [UserListVM] Error: \(error)")
        }
        
        isLoading = false
    }
    
    /// User részletes adatainak betöltése ASYNC LET-TEL
    /// **Ez a 6. parancs kulcsfontosságú része!**
    ///
    /// **async let pattern:**
    /// - 3 független API endpoint
    /// - Párhuzamos fetch (nem szekvenciális!)
    /// - Egy UserDetailInfo aggregálja őket
    ///
    /// **Timeline példa:**
    /// ```
    /// T=0s:   3 fetch indul egyszerre
    /// T=1.2s: postCount kész
    /// T=1.5s: commentCount kész
    /// T=1.8s: activityScore kész
    /// T=1.8s: UserDetailInfo összeáll
    /// TOTAL: 1.8s (nem 1.2+1.5+1.8 = 4.5s!)
    /// ```
    func loadUserDetail(user: User) async {
        guard !isLoadingDetail else { return }
        
        print("🔄 [UserListVM] Loading details for user \(user.id)...")
        
        isLoadingDetail = true
        errorMessage = nil
        
        do {
            // ═══════════════════════════════════════════════════════
            // 🌟 ASYNC LET PATTERN - PÁRHUZAMOS FETCH
            // ═══════════════════════════════════════════════════════
            
            // Mindhárom fetch AZONNAL elindul (párhuzamosan!)
            async let postCount = apiService.fetchUserPostCount(userID: user.id)
            async let commentCount = apiService.fetchUserCommentCount(userID: user.id)
            async let activityScore = apiService.fetchUserActivityScore(userID: user.id)
            
            // await: Itt várunk mindhárom eredményre
            // try await: Mindhárom lehet throw-ol
            // (postCount, commentCount, activityScore): Tuple destructuring
            let (posts, comments, score) = try await (postCount, commentCount, activityScore)
            
            // ═══════════════════════════════════════════════════════
            // Aggregált modell létrehozása
            // ═══════════════════════════════════════════════════════
            
            selectedUserDetail = UserDetailInfo(
                user: user,
                postCount: posts,
                commentCount: comments,
                activityScore: score
            )
            
            print("✅ [UserListVM] User details loaded:")
            print("   → Posts: \(posts)")
            print("   → Comments: \(comments)")
            print("   → Activity: \(String(format: "%.1f", score))")
            
        } catch {
            errorMessage = (error as? NetworkError)?.errorDescription ?? error.localizedDescription
            print("❌ [UserListVM] Detail error: \(error)")
        }
        
        isLoadingDetail = false
    }
    
    /// Refresh
    func refresh() async {
        await loadUsers()
    }
    
    /// Clear error
    func clearError() {
        errorMessage = nil
    }
    
    /// Clear selected user detail
    func clearSelectedUser() {
        selectedUserDetail = nil
    }
    
    // MARK: - Computed Properties
    
    var hasUsers: Bool {
        !users.isEmpty
    }
}

// MARK: - Architecture Notes
/*
 🎯 async let Pattern Deep Dive:
 
 1️⃣  Miért async let és nem TaskGroup?
 
 async let előnyei (2-5 task):
 - ✅ Egyszerűbb syntax
 - ✅ Type-safe (különböző típusok)
 - ✅ Tuple destructuring
 - ✅ Tisztább kód
 
 TaskGroup (5+ task):
 - Dinamikus task szám
 - Ugyanaz a típus
 - Loop-ban generált
 
 Ebben a példában 3 fix task van, ezért async let jobb!
 
 
 2️⃣  Lifecycle Timeline:
 
 T=0.0s: loadUserDetail() hívás
         ↓
 T=0.0s: async let postCount = ...       ← Task 1 indul
         async let commentCount = ...     ← Task 2 indul
         async let activityScore = ...    ← Task 3 indul
         
         ... Mindhárom párhuzamosan fut ...
         
 T=1.2s: postCount kész (leggyorsabb)
 T=1.5s: commentCount kész
 T=1.8s: activityScore kész (leglassabb)
         ↓
 T=1.8s: try await (postCount, commentCount, activityScore)
         → Tuple visszatér
         ↓
 T=1.8s: UserDetailInfo létrehozása
         ↓
 T=1.8s: selectedUserDetail = detail
         ↓
         SwiftUI re-render
 
 TOTAL: 1.8s (leglassabb task ideje)
 
 Ha szekvenciális lenne:
 1.2s + 1.5s + 1.8s = 4.5s ❌
 
 Időnyereség: 2.5x gyorsabb! 🚀
 
 
 3️⃣  Error Handling:
 
 Ha bármelyik task throw-ol:
 
 T=0.0s: 3 task indul
 T=1.0s: commentCount throws NetworkError.timeout
         ↓
         async let automatic cancellation ✅
         ↓
         postCount cancelled
         activityScore cancelled
         ↓
         try await throws NetworkError.timeout
         ↓
         catch block
 
 Structured Concurrency garantálja:
 - Automatikus cancellation
 - Nincs orphan task
 - Clean error propagation
 
 
 4️⃣  Tuple Destructuring:
 
 let (posts, comments, score) = try await (postCount, commentCount, activityScore)
 
 Miért jó?
 - Egy sorban 3 változó
 - Type-safe unpacking
 - Olvasható kód
 
 Alternatíva (verbose):
 let posts = try await postCount
 let comments = try await commentCount
 let score = try await activityScore
 // 3 sor helyett 1
 
 
 5️⃣  @MainActor Importance:
 
 @MainActor
 func loadUserDetail() async {
     // ... async let ...
     
     selectedUserDetail = detail  // ← UI update
     // Garantáltan Main thread!
 }
 
 Nélküle:
 - Background thread risk
 - UI update crash
 - Data race
 
 
 🎯 Comparison to TaskGroup:
 
 async let (ezt használjuk):
 ```swift
 async let a = fetch1()
 async let b = fetch2()
 async let c = fetch3()
 let (x, y, z) = try await (a, b, c)
 ```
 
 TaskGroup:
 ```swift
 try await withThrowingTaskGroup { group in
     group.addTask { try await fetch1() }
     group.addTask { try await fetch2() }
     group.addTask { try await fetch3() }
     
     var results: [Data] = []
     for try await result in group {
         results.append(result)
     }
 }
 ```
 
 async let: 6 sor, tisztább
 TaskGroup: 10+ sor, verbose
 
 Mindkettő párhuzamos, de async let egyszerűbb! ✅
 
 
 💡 Real-world Use Case:
 
 User Profile Screen:
 - User basic info
 - User posts
 - User comments
 - User activity
 - User settings
 
 async let:
 - Mindegyik párhuzamosan tölt
 - 1 API call ideje alatt mind betölt
 - Gyors UX
 
 
 🔗 Integration:
 
 UserListView
     ↓ tap user
 viewModel.loadUserDetail(user)
     ↓ async let
 3 API call párhuzamosan
     ↓ aggregate
 UserDetailInfo
     ↓ @Published
 UI update
     ↓
 UserDetailView megjelenik
 */

// MARK: - Preview Support
#if DEBUG
extension UserListViewModel {
    static var preview: UserListViewModel {
        let vm = UserListViewModel()
        vm.users = User.mockList(count: 10)
        return vm
    }
    
    static var previewWithDetail: UserListViewModel {
        let vm = UserListViewModel()
        vm.users = User.mockList(count: 10)
        vm.selectedUserDetail = .preview
        return vm
    }
}
#endif

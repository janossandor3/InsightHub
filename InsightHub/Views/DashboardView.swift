//
//  DashboardView.swift
//  InsightHub
//
//  Created by Jani on 12/9/25.
//

import SwiftUI

// MARK: - DashboardView
/// A fő dashboard képernyő
/// iPhone: Vertikális lista layout
/// iPad: Grid (több oszlopos) layout
/// Később itt jelenítjük meg a valós időben gyűjtött adatokat
struct DashboardView: View {
    
    // MARK: - ViewModel
    /// @StateObject: ViewModel lifecycle-ját a View kezeli
    /// ViewModel automatikusan létrejön amikor a View megjelenik
    /// @MainActor garantálja a Main thread-en történő UI update-et
    @StateObject private var viewModel = DashboardViewModel()
    
    // MARK: - Environment
    /// horizontalSizeClass: megmondja, hogy kompakt (.compact) vagy tágas (.regular) a layout
    /// iPhone portrait: .compact
    /// iPad vagy iPhone landscape: .regular (általában)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    // MARK: - Computed Properties
    /// Eldönti, hogy kompakt vagy tágas layout-ot használjunk
    /// Ez alapján váltunk lista és grid között
    private var isCompact: Bool {
        horizontalSizeClass == .compact
    }
    
    // MARK: - Body
    var body: some View {
        Group {
            // Content state machine
            if viewModel.isLoading && !viewModel.hasData {
                // Loading state (első betöltés)
                loadingView
            } else if let errorMessage = viewModel.errorMessage, !viewModel.hasData {
                // Error state (nincs adat és van hiba)
                errorView(message: errorMessage)
            } else if viewModel.hasData {
                // Success state (van adat)
                contentView
            } else {
                // Empty state (még nincs adat, de nincs hiba sem)
                emptyStateView
            }
        }
        .navigationTitle("Dashboard")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                // Refresh button
                Button {
                    Task {
                        await viewModel.refresh()
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
            }
        }
        // Automatikus betöltés amikor a view megjelenik
        .task {
            await viewModel.loadData()
        }
        // Pull to refresh support
        .refreshable {
            await viewModel.refresh()
        }
        // Error alert
        .alert("Hiba történt", isPresented: .constant(viewModel.errorMessage != nil && viewModel.hasData)) {
            Button("Rendben") {
                viewModel.clearError()
            }
            Button("Újra") {
                Task {
                    await viewModel.retry()
                }
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
    }
    
    // MARK: - Loading View
    /// Betöltés folyamatban nézet
    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Adatok betöltése...")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text("Párhuzamos API hívások TaskGroup-pal")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
    /// Hiba nézet (amikor nincs még adat)
    private func errorView(message: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.red)
            
            Text("Hiba történt")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button {
                Task {
                    await viewModel.retry()
                }
            } label: {
                Label("Újrapróbálás", systemImage: "arrow.clockwise")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isLoading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    // MARK: - Content View
    /// Tartalom nézet (amikor van adat)
    private var contentView: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Statistics section
                if !viewModel.dashboardData.statistics.isEmpty {
                    statisticsSection
                }
                
                // Users section
                if !viewModel.dashboardData.users.isEmpty {
                    usersSection
                }
                
                // Products section
                if !viewModel.dashboardData.products.isEmpty {
                    productsSection
                }
            }
            .padding()
        }
        // Overlay loading indicator when refreshing
        .overlay {
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThinMaterial)
            }
        }
    }
    
    // MARK: - Statistics Section
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Statisztikák")
                .font(.title3)
                .fontWeight(.bold)
            
            // Grid vagy Lista layout device alapján
            if isCompact {
                // iPhone: 2 oszlopos grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(viewModel.dashboardData.statistics) { stat in
                        StatisticCard(statistic: stat)
                    }
                }
            } else {
                // iPad: 3 oszlopos grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(viewModel.dashboardData.statistics) { stat in
                        StatisticCard(statistic: stat)
                    }
                }
            }
        }
    }
    
    // MARK: - Users Section
    private var usersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Felhasználók (\(viewModel.dashboardData.users.count))")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Spacer()
                
                // Navigate to full user list
                NavigationLink {
                    UserListView()
                } label: {
                    Text("Mind")
                        .font(.subheadline)
                        .foregroundStyle(.blue)
                }
            }
            
            ForEach(viewModel.dashboardData.users.prefix(5)) { user in
                UserRow(user: user)
            }
        }
    }
    
    // MARK: - Products Section
    private var productsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Termékek (\(viewModel.dashboardData.products.count))")
                .font(.title3)
                .fontWeight(.bold)
            
            ForEach(viewModel.dashboardData.products.prefix(5)) { product in
                ProductRow(product: product)
            }
        }
    }
    
    // MARK: - Empty State View
    /// Placeholder nézet, amíg nincs adat
    /// Vizuális feedback a felhasználónak
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("InsightHub Dashboard")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Az adatok betöltése hamarosan...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            // Debug információ: milyen layout módban vagyunk
            Text(isCompact ? "📱 iPhone Layout (Lista)" : "📱 iPad Layout (Grid)")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.top, 8)
        }
        .padding()
    }
}

// MARK: - Previews
#Preview("Empty State") {
    NavigationStack {
        DashboardView()
    }
}

// MARK: - Architecture Notes
/*
 📱 DashboardView Szerepe:
 
 1. Platform Adaptive Layout:
    - @Environment(\.horizontalSizeClass) alapján dönt
    - iPhone: List alapú vertikális elrendezés (2 oszlopos grid)
    - iPad: LazyVGrid több oszloppal (3 oszlopos grid)
 
 2. MVVM Pattern:
    - @StateObject DashboardViewModel-t használ
    - A View csak megjelenít, minden logika a ViewModelben van
    - Reactive: @Published változók automatikus UI update-et triggerelnek
 
 3. State Management:
    - Loading state: ProgressView megjelenítés
    - Error state: Hibaüzenet és retry button
    - Success state: Adatok megjelenítése card-okkal
    - Empty state: Placeholder amikor nincs adat
 
 4. Swift Concurrency Integration:
    - .task { await viewModel.loadData() } - automatikus betöltés
    - .refreshable - pull-to-refresh support
    - Button action: Task { await ... } - async hívások UI-ból
 
 5. User Experience:
    - Loading indicator első betöltésnél
    - Overlay loading indicator refresh-nél
    - Error alert amikor már van adat
    - Error screen amikor még nincs adat
    - Pull-to-refresh támogatás
    - Toolbar refresh button
 
 🎯 Structured Concurrency Flow:
 
 User Interaction
        ↓
 Button → Task { await viewModel.method() }
        ↓
 ViewModel (@MainActor)
        ↓
 Repository (actor) → TaskGroup párhuzamos fetch
        ↓
 API Service (actor) → Mock vagy Real API
        ↓
 Response → Repository aggregálja
        ↓
 ViewModel frissíti @Published property-t
        ↓
 SwiftUI automatikus re-render
 
 🏗️ Layout stratégia:
 
 iPhone (Compact) - 2 oszlopos grid:
 ┌──────────┬──────────┐
 │  Stat 1  │  Stat 2  │
 ├──────────┼──────────┤
 │  Stat 3  │  Stat 4  │
 └──────────┴──────────┘
 ┌──────────────────────┐
 │      User 1          │
 ├──────────────────────┤
 │      User 2          │
 └──────────────────────┘
 
 iPad (Regular) - 3 oszlopos grid:
 ┌─────────┬─────────┬─────────┐
 │ Stat 1  │ Stat 2  │ Stat 3  │
 ├─────────┼─────────┼─────────┤
 │ Stat 4  │ Stat 5  │ Stat 6  │
 └─────────┴─────────┴─────────┘
 ┌──────────────────────────────┐
 │         User 1               │
 ├──────────────────────────────┤
 │         User 2               │
 └──────────────────────────────┘
*/

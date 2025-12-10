//
//  StatisticsGrid.swift
//  InsightHub
//
//  Created by Jani on 12/10/25.
//

import SwiftUI

// MARK: - Statistics Grid
/// Statisztika kártyák grid layoutja row-aware height syncing-gel
///
/// **Miért külön komponens?**
/// - LazyVGrid: Nem tud row-wise height syncing-et
/// - Manual rows: Teljes kontroll minden sor felett
/// - Reusable: iPhone/iPad különböző oszlopszámmal
///
/// **Használat:**
/// ```swift
/// StatisticsGrid(
///     statistics: viewModel.dashboardData.statistics,
///     columns: 2  // iPhone
/// )
/// ```
struct StatisticsGrid: View {
    
    // MARK: - Properties
    
    /// Statisztikák listája
    let statistics: [Statistic]
    
    /// Oszlopok száma (2 = iPhone, 3 = iPad)
    let columns: Int
    
    /// Spacing sorok között
    let spacing: CGFloat
    
    // MARK: - Initialization
    
    init(
        statistics: [Statistic],
        columns: Int,
        spacing: CGFloat = 12
    ) {
        self.statistics = statistics
        self.columns = columns
        self.spacing = spacing
    }
    
    // MARK: - Body
    
    var body: some View {
        // Array felosztása sorokra
        // Példa: [1,2,3,4,5,6] → [[1,2], [3,4], [5,6]] ha columns = 2
        let rows = statistics.chunked(into: columns)
        
        VStack(spacing: spacing) {
            // Minden sor külön StatisticsRow-ba kerül
            // Enumerate: index kell a ForEach id-hez
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                StatisticsRow(
                    statistics: row,
                    spacing: spacing
                )
            }
        }
    }
}

// MARK: - Statistics Row
/// Egy sor statisztika kártyák height syncing-gel
///
/// **Felelősség:**
/// - Egy sort reprezentál a grid-ben
/// - Height syncing ezen a szinten történik
/// - Minden sor independent (nem befolyásolja a többi sort)
///
/// **Height Syncing Flow:**
/// 1. @State maxHeight = 0 (kezdeti érték)
/// 2. Card-ok renderelnek natural height-tal
/// 3. syncHeight() reportolja a magasságokat
/// 4. maxHeight = legnagyobb elem magassága
/// 5. Re-render: minden card maxHeight-tal
/// 6. Stabil layout (nem változik tovább)
struct StatisticsRow: View {
    
    // MARK: - Properties
    
    /// Statisztikák ebben a sorban
    let statistics: [Statistic]
    
    /// Spacing card-ok között
    let spacing: CGFloat
    
    /// Maximális magasság ebben a sorban
    /// @State: Lokális state, csak ez a row használja
    @State private var maxHeight: CGFloat = 0
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: spacing) {
            ForEach(statistics) { stat in
                StatisticCard(statistic: stat)
                    // Conditional frame:
                    // - maxHeight > 0: Explicit height (synced)
                    // - maxHeight = 0: Natural height (measuring)
                    .frame(height: maxHeight > 0 ? maxHeight : nil)
                    // syncHeight: Reportolja a magasságot és frissíti maxHeight-ot
                    .syncHeight(in: $maxHeight)
            }
        }
    }
}

// MARK: - Architecture Notes
/*
 🏗️ StatisticsGrid Architecture Deep Dive:
 
 1️⃣  Miért nem LazyVGrid?
 
 LazyVGrid probléma:
 ┌──────────┬──────────┐
 │  Card 1  │  Card 2  │
 │  120pt   │  150pt   │  ← Különböző magasságok!
 └──────────┴──────────┘
 ┌──────────┬──────────┐
 │  Card 3  │  Card 4  │
 │  140pt   │  110pt   │  ← Nem egyeznek!
 └──────────┴──────────┘
 
 Manual rows megoldás:
 ┌──────────┬──────────┐
 │  Card 1  │  Card 2  │
 │  150pt   │  150pt   │  ← Synced!
 └──────────┴──────────┘
 ┌──────────┬──────────┐
 │  Card 3  │  Card 4  │
 │  140pt   │  140pt   │  ← Synced!
 └──────────┴──────────┘
 
 
 2️⃣  Component Hierarchy:
 
 StatisticsGrid
     │
     ├─ VStack (rows container)
     │   │
     │   ├─ StatisticsRow (row 1)
     │   │   │
     │   │   ├─ HStack (cards container)
     │   │   │   │
     │   │   │   ├─ StatisticCard
     │   │   │   │   └─ syncHeight()
     │   │   │   │
     │   │   │   └─ StatisticCard
     │   │   │       └─ syncHeight()
     │   │   │
     │   │   └─ @State maxHeight (row-local)
     │   │
     │   └─ StatisticsRow (row 2)
     │       └─ ... same structure
     │
     └─ chunked(into: columns)
 
 
 3️⃣  Data Flow Example:
 
 Input:
 statistics = [s1, s2, s3, s4, s5, s6]
 columns = 2
 
 Step 1: Chunking
 rows = [[s1, s2], [s3, s4], [s5, s6]]
 
 Step 2: Row creation
 ForEach(rows) → 3 StatisticsRow instances
 
 Step 3: Height syncing per row
 Row 1: maxHeight1 = max(s1.height, s2.height)
 Row 2: maxHeight2 = max(s3.height, s4.height)
 Row 3: maxHeight3 = max(s5.height, s6.height)
 
 Note: maxHeight1 ≠ maxHeight2 ≠ maxHeight3 (independent!)
 
 
 4️⃣  Why @State maxHeight in StatisticsRow?
 
 @State placement options:
 
 A) StatisticsGrid level (ROSSZ):
 ```swift
 struct StatisticsGrid: View {
     @State var maxHeight: CGFloat = 0  // Global
     // Probléma: Minden sor ugyanazt a maxHeight-ot használja!
 }
 ```
 
 B) StatisticsRow level (JÓ):
 ```swift
 struct StatisticsRow: View {
     @State var maxHeight: CGFloat = 0  // Per-row
     // Előny: Minden sor independent height sync
 }
 ```
 
 
 5️⃣  Lifecycle Timeline:
 
 T0: Initial render
     StatisticsRow appears
     maxHeight = 0
     
 T1: Cards render natural height
     Card1: 120pt
     Card2: 150pt
     
 T2: syncHeight() reports
     Preference: 120pt
     Preference: 150pt
     
 T3: maxHeight updated
     maxHeight = max(120, 150) = 150
     
 T4: Re-render with explicit height
     Card1: .frame(height: 150)
     Card2: .frame(height: 150)
     
 T5: Stable
     No more changes
 
 
 6️⃣  ForEach ID Strategy:
 
 ```swift
 ForEach(Array(rows.enumerated()), id: \.offset)
 ```
 
 Why enumerated()?
 - rows = [[Statistic]] (2D array)
 - [Statistic] is not Identifiable
 - Need unique ID per row
 
 Options:
 A) id: \.offset (index-based) ← We use this
 B) id: \.element.first?.id (fragile)
 C) Wrap in struct with ID (overkill)
 
 \.offset is safe because:
 - Rows don't reorder
 - Rows don't insert/delete mid-array
 - Simple dashboard use case
 
 
 7️⃣  Performance Considerations:
 
 Chunking cost:
 - O(n) time complexity
 - Done once per statistics change
 - Negligible for small arrays (<100)
 
 Re-render cost:
 - Initial: 2 renders per row (measure + apply)
 - After: 0 renders (stable)
 
 Memory:
 - N StatisticsRow instances (N = rows count)
 - Each row: 1 @State variable (8 bytes)
 - Total: ~8N bytes overhead (minimal)
 
 
 8️⃣  Responsive Columns:
 
 Current:
 - iPhone: columns = 2 (hardcoded)
 - iPad: columns = 3 (hardcoded)
 
 Future enhancement:
 ```swift
 StatisticsGrid(
     statistics: stats,
     columns: UIDevice.current.userInterfaceIdiom == .pad ? 3 : 2
 )
 ```
 
 Or adaptive:
 ```swift
 @Environment(\.horizontalSizeClass) var sizeClass
 let columns = sizeClass == .regular ? 3 : 2
 ```
 
 
 🎯 Comparison to Alternatives:
 
 | Approach | Row Height | Code Complexity | Flexibility |
 |----------|-----------|-----------------|-------------|
 | LazyVGrid | ❌ Independent | ✅ Simple | ⚠️ Limited |
 | Manual + syncHeight | ✅ Synced | ⚠️ Medium | ✅ Full |
 | GeometryReader only | ⚠️ Manual | ❌ Complex | ✅ Full |
 | Fixed height | ✅ Same | ✅ Simple | ❌ Inflexible |
 
 
 💡 When to Use This Pattern:
 
 ✅ Use manual rows + syncHeight when:
 - Need row-wise height consistency
 - Dynamic content (varying heights)
 - Small-medium datasets (< 100 items)
 - Grid with 2-4 columns
 
 ❌ Don't use when:
 - All items same height (use LazyVGrid)
 - Large datasets (performance)
 - Single column (use VStack)
 - Scrolling performance critical
 
 
 🔗 Related Patterns:
 
 - PreferenceKey: Communication mechanism
 - GeometryReader: Size measurement
 - @State: Local state management
 - Chunked: Array transformation
 */

// MARK: - Preview
#if DEBUG
#Preview("Statistics Grid - 2 Columns") {
    StatisticsGrid(
        statistics: [
            .preview1,
            .preview2,
            .preview3,
            Statistic(
                id: "test",
                title: "Very Long Title That Spans Multiple Lines For Testing",
                value: 12345,
                unit: "db",
                change: 15.5,
                period: "vs last month",
                category: .users,
                timestamp: Date()
            ),
            Statistic.mock(category: .sales),
            Statistic.mock(category: .revenue)
        ],
        columns: 2
    )
    .padding()
}

#Preview("Statistics Grid - 3 Columns (iPad)") {
    StatisticsGrid(
        statistics: Statistic.mockList(count: 9),
        columns: 3
    )
    .padding()
    .previewDevice("iPad Pro (12.9-inch)")
}
#endif

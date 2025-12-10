//
//  HEIGHT_SYNCING_GUIDE.swift
//  InsightHub - Height Syncing Implementation Guide
//
//  Created by Jani on 12/10/25.
//

/*
 
 ╔═══════════════════════════════════════════════════════════════╗
 ║                                                               ║
 ║              🎨 ROW-AWARE HEIGHT SYNCING                     ║
 ║            PreferenceKey + GeometryReader Pattern            ║
 ║                                                               ║
 ╚═══════════════════════════════════════════════════════════════╝
 
 
 🎯 PROBLÉMA:
 ═══════════════════════════════════════════════════════════════
 
 Grid layout-ban a card-ok különböző magasságúak, mert
 dinamikus tartalommal rendelkeznek (hosszú/rövid szövegek).
 
 Előtte (LazyVGrid):
 ┌──────────┬──────────┐
 │  Card 1  │  Card 2  │
 │  120pt   │  150pt   │  ← Különböző!
 └──────────┤          │
            └──────────┘
 
 Cél: Minden sor card-jei egyforma magasak:
 ┌──────────┬──────────┐
 │  Card 1  │  Card 2  │
 │  150pt   │  150pt   │  ← Synced!
 └──────────┴──────────┘
 
 
 ✅ MEGOLDÁS OVERVIEW:
 ═══════════════════════════════════════════════════════════════
 
 4 új komponens:
 
 1. HeightPreferenceKey.swift
    → SwiftUI Preference Key a magasság kommunikációhoz
 
 2. Array+Chunked.swift
    → Array extension sorokra osztáshoz
 
 3. StatisticsGrid.swift
    → Grid komponens row-aware layout-tal
 
 4. DashboardView.swift (módosítva)
    → StatisticsGrid használata
 
 
 ═══════════════════════════════════════════════════════════════
 📄 1. HEIGHTPREFERENCEKEY - KOMMUNIKÁCIÓS PROTOKOLL
 ═══════════════════════════════════════════════════════════════
 
 Location: Utilities/HeightPreferenceKey.swift
 
 **Mi az a PreferenceKey?**
 
 SwiftUI-ban normál adatfolyam: Parent → Child (top-down)
 PreferenceKey: Child → Parent (bottom-up)
 
 
 **Lifecycle Flow:**
 
 ┌─────────────────────────────────────────┐
 │          Parent View                     │
 │  @State var maxHeight: CGFloat = 0      │
 └──────────────┬──────────────────────────┘
                │
      ┌─────────┴─────────┐
      ↓                   ↓
 ┌─────────┐         ┌─────────┐
 │ Card1   │         │ Card2   │
 │ 120pt   │         │ 150pt   │
 └────┬────┘         └────┬────┘
      │                   │
      │ .preference()     │ .preference()
      │   (120pt)         │   (150pt)
      └─────────┬─────────┘
                ↓
     HeightPreferenceKey.reduce()
       max(120, 150) = 150
                ↓
    .onPreferenceChange(150)
                ↓
      maxHeight = 150
                ↓
     Parent re-renders
                ↓
 ┌─────────┐         ┌─────────┐
 │ Card1   │         │ Card2   │
 │ 150pt   │         │ 150pt   │
 └─────────┘         └─────────┘
 
 
 **Code:**
 
 ```swift
 struct HeightPreferenceKey: PreferenceKey {
     static var defaultValue: CGFloat = 0
     
     static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
         value = max(value, nextValue())  // Legnagyobb elem
     }
 }
 ```
 
 
 **View Extension:**
 
 ```swift
 extension View {
     func syncHeight(in height: Binding<CGFloat>) -> some View {
         self
             .background(
                 GeometryReader { geo in
                     Color.clear.preference(
                         key: HeightPreferenceKey.self,
                         value: geo.size.height
                     )
                 }
             )
             .onPreferenceChange(HeightPreferenceKey.self) { newHeight in
                 height.wrappedValue = max(height.wrappedValue, newHeight)
             }
     }
 }
 ```
 
 
 ═══════════════════════════════════════════════════════════════
 📄 2. ARRAY+CHUNKED - SOROKRA OSZTÁS
 ═══════════════════════════════════════════════════════════════
 
 Location: Utilities/Array+Chunked.swift
 
 **Cél:**
 1D array → 2D array (sorok)
 
 **Példa:**
 
 ```swift
 let stats = [s1, s2, s3, s4, s5, s6]
 let rows = stats.chunked(into: 2)
 // Result: [[s1, s2], [s3, s4], [s5, s6]]
 ```
 
 **Implementation:**
 
 ```swift
 extension Array {
     func chunked(into size: Int) -> [[Element]] {
         stride(from: 0, to: count, by: size).map { startIndex in
             let endIndex = Swift.min(startIndex + size, count)
             return Array(self[startIndex..<endIndex])
         }
     }
 }
 ```
 
 **Breakdown:**
 
 1. stride(from: 0, to: 7, by: 2) → [0, 2, 4, 6]
 2. Map each startIndex:
    - 0: self[0..<2] = [s1, s2]
    - 2: self[2..<4] = [s3, s4]
    - 4: self[4..<6] = [s5, s6]
    - 6: self[6..<7] = [s7]
 3. Result: [[s1, s2], [s3, s4], [s5, s6], [s7]]
 
 
 ═══════════════════════════════════════════════════════════════
 📄 3. STATISTICSGRID - GRID KOMPONENS
 ═══════════════════════════════════════════════════════════════
 
 Location: Views/Shared/StatisticsGrid.swift
 
 **Struktúra:**
 
 ```
 StatisticsGrid
   └─ VStack (rows)
       ├─ StatisticsRow (row 1)
       │   └─ HStack
       │       ├─ Card1 .syncHeight()
       │       └─ Card2 .syncHeight()
       │       @State maxHeight (row-local)
       │
       └─ StatisticsRow (row 2)
           └─ ... same
 ```
 
 **StatisticsGrid:**
 
 ```swift
 struct StatisticsGrid: View {
     let statistics: [Statistic]
     let columns: Int
     
     var body: some View {
         let rows = statistics.chunked(into: columns)
         
         VStack(spacing: 12) {
             ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                 StatisticsRow(statistics: row)
             }
         }
     }
 }
 ```
 
 **StatisticsRow:**
 
 ```swift
 struct StatisticsRow: View {
     let statistics: [Statistic]
     @State private var maxHeight: CGFloat = 0
     
     var body: some View {
         HStack(spacing: 12) {
             ForEach(statistics) { stat in
                 StatisticCard(statistic: stat)
                     .frame(height: maxHeight > 0 ? maxHeight : nil)
                     .syncHeight(in: $maxHeight)
             }
         }
     }
 }
 ```
 
 **Key Points:**
 
 1. @State maxHeight: Lokális, csak egy sorra
 2. Conditional frame: maxHeight > 0 ? explicit : natural
 3. syncHeight: Reportolja és frissíti maxHeight-ot
 
 
 ═══════════════════════════════════════════════════════════════
 📄 4. DASHBOARDVIEW - INTEGRÁCIÓ
 ═══════════════════════════════════════════════════════════════
 
 **Előtte (LazyVGrid):**
 
 ```swift
 LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
     ForEach(statistics) { stat in
         StatisticCard(statistic: stat)
     }
 }
 ```
 
 **Utána (StatisticsGrid):**
 
 ```swift
 StatisticsGrid(
     statistics: viewModel.dashboardData.statistics,
     columns: isCompact ? 2 : 3
 )
 ```
 
 **Változások:**
 
 - ✅ Egyszerűbb kód (1 sor vs 10)
 - ✅ Row-aware height syncing
 - ✅ Reusable komponens
 - ✅ iPhone/iPad adaptív
 
 
 ═══════════════════════════════════════════════════════════════
 🔄 TELJES LIFECYCLE PÉLDA
 ═══════════════════════════════════════════════════════════════
 
 Input:
 statistics = [s1(120pt), s2(150pt), s3(140pt), s4(110pt)]
 columns = 2
 
 
 Step 1: Chunking
 ─────────────────────────────────────────────────────────────
 rows = [[s1, s2], [s3, s4]]
 
 
 Step 2: Create StatisticsRow instances
 ─────────────────────────────────────────────────────────────
 Row 1: StatisticsRow([s1, s2])
 Row 2: StatisticsRow([s3, s4])
 
 
 Step 3: Row 1 - Initial Render
 ─────────────────────────────────────────────────────────────
 @State maxHeight1 = 0
 
 s1.frame(height: nil) → natural 120pt
 s2.frame(height: nil) → natural 150pt
 
 
 Step 4: Row 1 - Height Reporting
 ─────────────────────────────────────────────────────────────
 s1.syncHeight() → preference(120)
 s2.syncHeight() → preference(150)
 
 reduce: max(0, 120) = 120
 reduce: max(120, 150) = 150
 
 onPreferenceChange(150)
 maxHeight1 = 150
 
 
 Step 5: Row 1 - Re-render with Synced Height
 ─────────────────────────────────────────────────────────────
 s1.frame(height: 150) → explicit 150pt
 s2.frame(height: 150) → explicit 150pt
 
 ✅ Row 1 Stable
 
 
 Step 6: Row 2 - Same Process (Independent)
 ─────────────────────────────────────────────────────────────
 @State maxHeight2 = 0
 
 s3 (140pt), s4 (110pt)
 reduce: max(140, 110) = 140
 maxHeight2 = 140
 
 s3.frame(height: 140)
 s4.frame(height: 140)
 
 ✅ Row 2 Stable
 
 
 Final Result:
 ─────────────────────────────────────────────────────────────
 ┌──────────┬──────────┐
 │  s1      │  s2      │
 │  150pt   │  150pt   │  ← Row 1: Synced
 └──────────┴──────────┘
 ┌──────────┬──────────┐
 │  s3      │  s4      │
 │  140pt   │  140pt   │  ← Row 2: Synced
 └──────────┴──────────┘
 
 Note: Row 1 height ≠ Row 2 height (independent)
 
 
 ═══════════════════════════════════════════════════════════════
 💡 MIÉRT JÓ EZ A MEGOLDÁS?
 ═══════════════════════════════════════════════════════════════
 
 ✅ Dinamikus:
    - Nem kell hardcoded height
    - Automatikusan alkalmazkodik a tartalomhoz
 
 ✅ Row-aware:
    - Minden sor független
    - Különböző sorok különböző magasságúak lehetnek
 
 ✅ Rugalmas:
    - iPhone: 2 oszlop
    - iPad: 3 oszlop
    - Könnyen módosítható
 
 ✅ Performant:
    - Csak 2 render per row (measure + apply)
    - Stabil layout (nem re-render loop)
 
 ✅ SwiftUI-native:
    - Használ PreferenceKey-t (hivatalos API)
    - Deklaratív syntax
    - Type-safe
 
 
 ═══════════════════════════════════════════════════════════════
 🧪 TESZTELÉS
 ═══════════════════════════════════════════════════════════════
 
 1. Build és run (⌘R)
 
 2. Navigálj a Dashboard-ra
 
 3. Observe:
    - Statisztika kártyák egyforma magasak sorokban
    - Különböző sorok különböző magasságúak (ha kell)
    - Dinamikus tartalom (hosszú címek) nem törik el a layout-ot
 
 4. Teszteld különböző device-okon:
    - iPhone: 2 oszlopos grid
    - iPad: 3 oszlopos grid
 
 5. Pull-to-refresh és figyeld a re-layout-ot
 
 
 ═══════════════════════════════════════════════════════════════
 📊 PERFORMANCE METRICS
 ═══════════════════════════════════════════════════════════════
 
 Chunking:
 - Time: O(n)
 - Space: O(n)
 - One-time cost per data change
 
 Height Syncing:
 - Initial renders: 2 per row
 - Stable renders: 0 (no re-render loop)
 - Memory: ~8 bytes per row (@State)
 
 Total overhead:
 - Negligible for typical dashboard (< 20 cards)
 - No performance impact on 60fps scrolling
 
 
 ═══════════════════════════════════════════════════════════════
 🎓 KEY TAKEAWAYS
 ═══════════════════════════════════════════════════════════════
 
 1. PreferenceKey = Bottom-up communication
 2. GeometryReader = Size measurement
 3. @State per row = Independent syncing
 4. max() in reduce = Largest element wins
 5. Conditional frame = Measure then apply
 
 
 ═══════════════════════════════════════════════════════════════
 ✅ KÉSZ! HEIGHT SYNCING IMPLEMENTÁLVA! 🎉
 ═══════════════════════════════════════════════════════════════
 
 Most a grid layout-od professzionálisan néz ki,
 minden sorban a kártyák egyforma magasak! 🚀
 
 */
